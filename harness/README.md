# Runtime Lab

A one-node kind cluster that runs the same agent-sandbox `SandboxTemplate` on runc, gVisor
and Kata Containers. It currently runs a benign workload only. The escape replays and the
scoreboard are not here yet.

## Requirements

- Linux x86_64 with `/dev/kvm`
- Rootful Podman through passwordless `sudo`
- `kubectl`, `helm`, `curl` and `zstd`

Tested on Debian 13 under WSL2 only (2026-12-20).

## Use

| Command | What it does |
|---|---|
| `harness/lab.sh up` | Downloads pinned releases into `tmp/lab/` and builds the cluster |
| `harness/lab.sh smoke` | Prints PASS or FAIL for four checks on each runtime |
| `harness/lab.sh down` | Deletes the cluster and its network |

The smoke check confirms each runtime twice: by the kernel the pod sees, and by the handler
containerd recorded on the node.

## Settings that differ from defaults

gVisor uses its KVM platform, Kata uses its Go shim, and agent-sandbox's managed
NetworkPolicy is off. `research/2026-12-20-versions-and-compatibility.md` gives the reasons.
