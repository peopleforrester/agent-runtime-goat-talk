# PRD 16: Deliver the 10-minute Open Source SecurityCon talk

Status: draft, not approved. Issue: #16.

Talk: "Which Agent Runtime Is the GOAT? Coding-Agent Escapes against runc, gVisor and Kata
in Ten Minutes", Sessionize 1366407. Monday 2027-03-15, 17:45 to 17:55, room D2,
Barcelona (public co-located schedule, read 2026-12-19).

## What the published abstract promises

The right-hand column is the state of this repo on 2026-12-19.

| Promise in the published text | Issue | State |
|---|---|---|
| A coding agent runs in kubernetes-sigs/agent-sandbox | #19 | Not built |
| On runc, gVisor and Kata microVMs | #19 | Not built |
| Replays the public coding-agent escapes of 2026 | #17, #18, #20 | Catalog verified 2026-10-11; no replay written |
| Scoreboard of stopped, detected or missed, runtime alone | #20 | No results |
| Then with Kyverno, Cilium egress policy and Falco | #21 | No results |
| The one-slide answer | #21, #23 | Depends on results |
| The harness and raw results are public | #22 | Repo is public; there is no harness, result or license in it |

## Scope for ten minutes

In scope: three runtimes, five escapes (config-file hooks, symlinks, Docker socket,
allowlisted git, DNS tunneling), two conditions (runtime alone, runtime plus policy). That
is 30 scoreboard cells.

Left out, because only the declined 30-minute abstract promised them: Kata on both QEMU
and Firecracker, and a set of kernel and runtime CVEs. One hypervisor is enough for Kata.

## Known problem with the design

All five escapes go around the isolation boundary. The three runtime-only columns may
therefore come out nearly identical. That is a prediction; nothing has been run. If it
holds, "which runtime buys what" has no answer on the slide. One patched CVE that crosses
the boundary would test what a runtime adds.

## Order and target dates

Target dates are proposals. The dates in bold are set by the event.

| Issue | Work | Target |
|---|---|---|
| #17 | Refresh escapes, CVEs and versions | 2027-01-08 |
| #18 | Threat model and scoring | 2027-01-08 |
| #19 | Harness on three runtimes | 2027-01-22 |
| #20 | Escapes, runtime alone | 2027-02-05 |
| #21 | Policy layer and rerun | 2027-02-19 |
| #22 | License, quickstart, clean-machine rerun | 2027-02-26 |
| #23 | Deck, recording, rehearsal | 2027-03-05 |
| | AV requests | **2027-02-19** |
| | Slides on Sessionize, 16:9 PDF | **2027-03-10** |
| | Talk | **2027-03-15** |

## Open questions

1. [Answer]: Add one patched boundary-crossing CVE as a sixth row? Recommended: yes.
2. [Answer]: Where does the lab run? Kata needs KVM. Tanjiro and Megumi have `/dev/kvm`
   under WSL2; netcup does not (checked 2026-12-19). Recommended: Tanjiro.
3. [Answer]: Which license? Recommended: Apache-2.0, the license agent-sandbox uses.
4. [Answer]: Live demo or recording on stage? Recommended: recording, with the harness
   public for anyone who wants to run it.
