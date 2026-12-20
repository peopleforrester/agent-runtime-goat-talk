# Versions and Compatibility for the Lab, 2026-12-20

This covers the release, compatibility and CNCF items of issue #17. It does not cover the
escape catalog, new runtime CVEs or the two overlapping Barcelona talks. Those items are
still open, and `2026-10-11-verification.md` remains the last check of the catalog.

## Releases

Read from each project's GitHub releases on 2026-12-20. "Lab" is what
`harness/versions.env` pins.

| Project | Latest | Published | Lab |
|---|---|---|---|
| agent-sandbox | v1.0.15 | 2026-12-17 | v1.0.15 |
| gVisor | release-20261214.0 | 2026-12-16 | 20261214.0 |
| Kata Containers | 4.5.0 | 2026-12-18 | 4.5.0 |
| runc | v1.6.1 | 2026-12-18 | the version in the kind node image |
| Cilium | v1.20.6 | 2026-12-17 | 1.20.6 |
| Kyverno | v1.20.0 | 2026-11-12 | not installed yet (#21) |
| Falco | 0.45.2 | 2026-10-29 | not installed yet (#21) |
| Kubernetes | v1.38.0 | 2026-12-16 | v1.36.4 |
| kind | v0.33.0 | 2026-08-26 | v0.33.0 |

## Why Kubernetes 1.36 and not 1.38

- kind v0.33.0 lists node images for 1.34 to 1.37 in its release notes, none for 1.38.
- Cilium 1.20.6 names 1.33, 1.34, 1.35 and 1.36 as the versions it tests end to end
  (`Documentation/network/kubernetes/compatibility.rst` at tag v1.20.6).
- 1.36.4 is the newest version in both lists.

Kyverno's and Falco's supported Kubernetes versions have not been checked.

## Behavior that affects the lab

- **agent-sandbox manages a NetworkPolicy by default.** `SandboxTemplate` has
  `networkPolicyManagement`, default `Managed` (CRD in `sandbox-with-extensions.yaml`,
  v1.0.15). The lab sets `Unmanaged`, so the runtime-alone column measures the runtime and
  not a network policy. The talk should say so, because a default install differs.
- **Kata runs on its Go shim here, not the chart default.** Kata 4.5.0 defaults to
  `qemu-runtime-rs`. In a kind node it fails with "systemd dbus error", because the node
  runs no system D-Bus. The lab uses `qemu`, which the chart's `values.yaml` calls supported
  with no new features being added. Measured 2026-12-20.
- **gVisor runs on its KVM platform here, not the default, systrap.** Under WSL2 on Tanjiro
  systrap fails with "failed to install seccomp notify rules: device or resource busy",
  and `runsc --platform=kvm` works on the same node. The result slide should name the
  platform. Measured 2026-12-20.
- **Kata needs more shared memory than a kind node has.** It backs guest memory with
  `/dev/shm`, which is 63 MB there, and QEMU exits. The lab remounts it at 8 GB. Measured
  2026-12-20.
- **The lab network matches the uplink MTU.** With a 1400-byte WSL2 uplink and Podman's
  1500-byte bridge, IPv4 image pulls stalled in the TLS handshake. Measured 2026-12-20.
- **gVisor ships as a tarball** with a `gvisor-bin/` directory that `runsc` needs beside it.

## CNCF status

Read from `cncf/landscape` `landscape.yml` on 2026-12-20: gVisor is Sandbox (accepted
2026-09-28). Kyverno, Falco and Cilium are Graduated. The Kata Containers entry carries no
CNCF project field.
