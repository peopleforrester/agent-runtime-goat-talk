#!/usr/bin/env bash
# ABOUTME: Brings up, checks and tears down the kind lab with agent-sandbox on runc, gVisor and Kata.
# ABOUTME: Usage: harness/lab.sh up|smoke|down. Needs Linux amd64, /dev/kvm, kubectl, helm, rootful Podman.
set -euo pipefail

ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
HERE=$ROOT/harness
WORK=$ROOT/tmp/lab
# shellcheck source=harness/versions.env
source "$HERE/versions.env"

CLUSTER=${LAB_CLUSTER:-runtime-goat}
NODE=$CLUSTER-control-plane
# Kata's Go shim. The chart's default, qemu-runtime-rs, needs a system D-Bus to create its
# cgroup, and kind node images do not run one.
KATA_CLASS=kata-qemu
RUNTIMES=(runc gvisor "$KATA_CLASS")
export KUBECONFIG=$WORK/kubeconfig

step() { printf '[%s] %s\n' "$(date +%H:%M:%S)" "$*"; }
die() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

# Nested runtimes need rootful Podman; sudo is used only for podman and kind.
engine() { sudo -n podman "$@"; }
kind_() {
    sudo -n env KIND_EXPERIMENTAL_PROVIDER=podman KIND_EXPERIMENTAL_PODMAN_NETWORK="$CLUSTER" \
        "$WORK/bin/kind" "$@"
}

fetch() { # url sha256 dest
    if [ ! -f "$3" ] || ! echo "$2  $3" | sha256sum -c --status; then
        step "Downloading ${3##*/}"
        curl -fL --progress-bar --retry 3 "$1" -o "$3"
        echo "$2  $3" | sha256sum -c --status || die "checksum mismatch for $1"
    fi
}

preflight() {
    [ "$(uname -sm)" = "Linux x86_64" ] || die "needs Linux x86_64"
    [ -e /dev/kvm ] || die "no /dev/kvm; Kata cannot start"
    for tool in curl helm kubectl sudo podman zstd; do
        command -v "$tool" >/dev/null || die "$tool is not installed"
    done
    engine info >/dev/null || die "podman is not usable through passwordless sudo"
}

download() {
    local gh=https://github.com
    mkdir -p "$WORK/bin"
    fetch "$gh/kubernetes-sigs/kind/releases/download/$KIND_VERSION/kind-linux-amd64" \
        "$KIND_SHA256" "$WORK/bin/kind"
    chmod +x "$WORK/bin/kind"
    fetch "$gh/kubernetes-sigs/agent-sandbox/releases/download/$AGENT_SANDBOX_VERSION/sandbox-with-extensions.yaml" \
        "$AGENT_SANDBOX_SHA256" "$WORK/agent-sandbox.yaml"
    fetch "$gh/google/gvisor/releases/download/release-$GVISOR_VERSION/gvisor-x86_64.tar.zstd" \
        "$GVISOR_SHA256" "$WORK/gvisor.tar.zstd"
    fetch "$gh/kata-containers/kata-containers/releases/download/$KATA_VERSION/kata-deploy-$KATA_VERSION.tgz" \
        "$KATA_CHART_SHA256" "$WORK/kata-deploy.tgz"
    fetch "https://helm.cilium.io/cilium-$CILIUM_VERSION.tgz" "$CILIUM_CHART_SHA256" "$WORK/cilium.tgz"
}

create_network() {
    # The bridge must match the uplink MTU: with a 1400-byte WSL2 uplink and a 1500-byte
    # bridge, image pulls from the node stall in the TLS handshake.
    local dev
    dev=$(ip -4 route show default | awk '{for (i = 1; i < NF; i++) if ($i == "dev") {print $(i + 1); exit}}')
    engine network exists "$CLUSTER" \
        || engine network create --opt mtu="$(cat "/sys/class/net/$dev/mtu")" "$CLUSTER" >/dev/null
}

install_gvisor() {
    mkdir -p "$WORK/gvisor"
    tar --zstd -xf "$WORK/gvisor.tar.zstd" -C "$WORK/gvisor"
    tar -C "$WORK/gvisor" -cf - . | engine exec -i "$NODE" tar --no-same-owner -C /usr/local/bin -xf -
    engine exec -i "$NODE" sh -c 'cat > /etc/containerd/runsc.toml' < "$HERE/runsc.toml"
    engine exec "$NODE" sh -c 'grep -q runtimes.runsc /etc/containerd/config.toml || cat >> /etc/containerd/config.toml <<EOF

[plugins."io.containerd.cri.v1.runtime".containerd.runtimes.runsc]
  runtime_type = "io.containerd.runsc.v1"
[plugins."io.containerd.cri.v1.runtime".containerd.runtimes.runsc.options]
  TypeUrl = "io.containerd.runsc.v1.options"
  ConfigPath = "/etc/containerd/runsc.toml"
EOF
systemctl restart containerd'
    kubectl wait --for=condition=Ready node --all --timeout=180s
}

render() { sed -e "s|@RUNTIME@|$1|g" -e "s|@IMAGE@|$WORKLOAD_IMAGE|g" "$HERE/manifests/sandbox.yaml.tmpl"; }

up() {
    preflight
    download
    if ! kind_ get clusters 2>/dev/null | grep -qx "$CLUSTER"; then
        step "Creating kind cluster $CLUSTER"
        create_network
        kind_ create cluster --name "$CLUSTER" --image "$NODE_IMAGE" --config "$HERE/kind.yaml" \
            --kubeconfig "$WORK/kubeconfig.root"
        sudo -n rm -f "$WORK/kubeconfig.root"
    fi
    # The node address, not the 127.0.0.1 port kind publishes: WSL2 mirrored networking
    # does not forward loopback ports to a rootful container.
    local ip
    ip=$(engine inspect "$NODE" --format '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}')
    (umask 077; kind_ get kubeconfig --name "$CLUSTER" 2>/dev/null \
        | sed -E "s|server: .*|server: https://$ip:6443|" > "$KUBECONFIG")
    step "Installing Cilium $CILIUM_VERSION"
    helm upgrade --install cilium "$WORK/cilium.tgz" -n kube-system \
        --set operator.replicas=1 --wait --timeout 10m >/dev/null
    kubectl wait --for=condition=Ready node --all --timeout=180s
    step "Installing gVisor $GVISOR_VERSION"
    install_gvisor
    step "Installing Kata $KATA_VERSION (QEMU, Go shim)"
    # Kata backs guest memory with /dev/shm, which is 63 MB in a kind node; QEMU dies there.
    engine exec "$NODE" mount -o remount,size=8g /dev/shm  # tmp-ok: resizes a mount inside the kind node, writes no file
    # No --wait: the install is a post-install hook, which Helm waits for anyway, and --wait
    # idles for 15 minutes before starting it.
    helm upgrade --install kata-deploy "$WORK/kata-deploy.tgz" -n kube-system \
        --set shims.disableAll=true --set shims.qemu.enabled=true \
        --set defaultShim.amd64=qemu --timeout 15m >/dev/null
    step "Installing agent-sandbox $AGENT_SANDBOX_VERSION"
    kubectl apply --server-side -f "$WORK/agent-sandbox.yaml" >/dev/null
    kubectl -n agent-sandbox-system rollout status deploy/agent-sandbox-controller --timeout=180s
    kubectl apply -f "$HERE/manifests/runtimeclass-runc.yaml" -f "$HERE/manifests/runtimeclass-gvisor.yaml"
    kubectl create namespace lab --dry-run=client -o yaml | kubectl apply -f - >/dev/null
    for rt in "${RUNTIMES[@]}"; do render "$rt" | kubectl apply -f - >/dev/null; done
    step "Lab is up"
}

sandbox_pod() { # the pod behind a claim, which a warm pool may have named
    local name
    name=$(kubectl -n lab get sandboxclaim "agent-$1" -o jsonpath='{.status.sandbox.name}')
    [ -n "$name" ] || die "claim agent-$1 has no sandbox"
    echo "$name"
}

check() { # label actual-ok
    if [ "$2" = 0 ]; then echo "PASS $1"; else echo "FAIL $1"; FAILED=1; fi
}

smoke() {
    FAILED=0
    local node_kernel pod kernel handler boot ok
    node_kernel=$(engine exec "$NODE" uname -r)
    for rt in "${RUNTIMES[@]}"; do
        ok=0; kubectl -n lab wait --for=condition=Ready "sandboxclaim/agent-$rt" --timeout=240s >/dev/null || ok=1
        check "$rt: sandbox claim is Ready" $ok
        if [ $ok != 0 ]; then
            kubectl -n lab get events --field-selector "type=Warning,involvedObject.name=agent-$rt" \
                -o jsonpath='{range .items[*]}{.message}{"\n"}{end}' | tail -1 | cut -c1-600
            continue
        fi
        pod=$(sandbox_pod "$rt")
        ok=0; [ "$(kubectl -n lab exec "$pod" -- echo hello)" = hello ] || ok=1
        check "$rt: benign command runs in pod $pod" $ok

        kernel=$(kubectl -n lab exec "$pod" -- uname -r)
        boot=$(kubectl -n lab exec "$pod" -- dmesg 2>/dev/null || true)
        ok=0
        case $rt in
            runc) [ "$kernel" = "$node_kernel" ] || ok=1 ;;
            gvisor) grep -q 'Starting gVisor' <<< "$boot" || ok=1 ;;
            *) [ "$kernel" != "$node_kernel" ] && ! grep -q 'Starting gVisor' <<< "$boot" || ok=1 ;;
        esac
        check "$rt: seen from inside, kernel $kernel (node $node_kernel)" $ok

        handler=$(engine exec "$NODE" sh -c "crictl inspectp \$(crictl pods -q --name '^$pod\$' --state ready) | grep -m1 -o '\"runtimeHandler\": *\"[^\"]*\"'" || true)
        ok=0
        case $rt in
            gvisor) grep -q '"runsc"' <<< "$handler" || ok=1 ;;
            *) grep -q "\"$rt\"" <<< "$handler" || ok=1 ;;
        esac
        check "$rt: seen from the node, ${handler:-no handler}" $ok
    done
    return $FAILED
}

down() {
    [ -x "$WORK/bin/kind" ] || die "no lab kind binary in $WORK/bin; nothing to tear down"
    kind_ delete cluster --name "$CLUSTER"
    engine network rm "$CLUSTER" >/dev/null
}

case ${1:-} in
    up) up ;;
    smoke) smoke ;;
    down) down ;;
    *) die "usage: harness/lab.sh up|smoke|down" ;;
esac
