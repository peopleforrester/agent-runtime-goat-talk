# Open Source SecurityCon EU 2027 (co-located), Barcelona: lightning cut of Clearing the Runtime Confusion

Status: submitted on Sessionize 2026-10-18, before the co-located CFP closed (2026-10-18
23:59 CEST). Co-located reviews begin 2026-10-22; speaker notifications are due Monday
2026-12-14. Issue #11 tracks it.

Submitted: yes, 2026-10-18 16:27 UTC (18:27 CEST). Evidence: the Sessionize "We have
received your submission" mail from CNCF-Hosted Co-located Events Europe 2027
(cncf-hosted-co-located-events-europe-2027@events.sessionize.com) to
michaelrishiforrester@gmail.com, dated Sun, 18 Oct 2026 16:27:40 +0000 (question 178).

## What it is

A 10-minute lightning version of the main session, for the Open Source SecurityCon event
co-located with KubeCon + CloudNativeCon EU 2027. One speaker, Michael Forrester. Same
runtimes, attack catalog, scoring and policy layer as `abstract/kubecon-eu-2027-session.md`
draft v6, cut down to fit ten minutes. Entered as a session from the speaker profile, then
attached to the co-located CFP; topic "Leveraging + Preparing for AI in OSS Security",
level Intermediate.

## Title as submitted

Which Agent Runtime Is the GOAT? Coding-Agent Escapes Against runc, gVisor and Kata in Ten Minutes

## Description as submitted

Containers are the Kubernetes default and microVMs cost the most, so which one is safe enough for a coding agent? This lightning talk measures it. It runs a coding agent in kubernetes-sigs/agent-sandbox on runc, gVisor and Kata microVMs, replays the public coding-agent escapes of 2026, and shows the scoreboard: which runtime stopped, detected or missed each attack, first alone and then with Kyverno, Cilium egress policy and Falco added.

In ten minutes, attendees get the one-slide answer: which runtime buys what, and which attacks no runtime stops without a policy layer. The harness and raw results are public, so anyone can rerun the scoreboard on their own cluster.

## Where the abstract lives

The draft is in `talks/talks-knowledge` (`peopleforrester/talks-knowledge`) at
`abstracts/kubecon-eu-2027-colocated/securitycon-runtime-goat-lightning.md`, and the
field-by-field Sessionize entry, with the sources for the five 2026 escapes, is talk 5 in
`abstracts/kubecon-eu-2027-colocated/sessionize-fields.md`. talks-knowledge is the source
of truth and wins where this file disagrees with it.

The title above is the one in the Sessionize confirmation mail (98 characters, under the
100 limit). The description is copied from talk 5 of the talks-knowledge field sheet, the
text Michael entered from (674 characters). The confirmation mail carries only the title,
and this repo's runs cannot open the Sessionize dashboard, so the description has not been
checked against the dashboard. The CFP is closed, so the submitted text no longer changes.

## Main session result

Not accepted. KubeCon + CloudNativeCon Europe 2027 declined the main session, "Clearing
the Runtime Confusion: Which Agent Runtime Is the GOAT?" (Sessionize 1358632), on
2026-12-07, the day main-CFP notifications were due. Its session page on Michael's
Sessionize account reads "Sorry, your session submission has been declined." It was
declined outright; the page says nothing of a waitlist.

Where the result was read: the notice is the session page of the KubeCon + CloudNativeCon
Europe 2027 event on Sessionize. conference-management#206 (its commit `a2f283b`) read it
first, in Michael's signed-in Chrome on 2026-12-07 at 2:50 pm ET (19:50 UTC); at 12:47 pm
ET the same day the page still read In Evaluation. The run on issue #12 read the page
again on 2026-12-08 at 00:27 UTC (2026-12-07, 7:27 pm ET) and it read the same.

No notification mail had arrived by that second read, so there is no mail sender or date
to give. A search of michaelrishiforrester@gmail.com across all folders at 00:27 UTC
shows nothing from KubeCon + CloudNativeCon Europe 2027 (via Sessionize)
<kubecon-cloudnativecon-europe-2027@events.sessionize.com> later than its submission
receipts of 2026-10-11. A notification mail would come from that address.

## Keep or withdraw

The decision does not arise. Keeping the lightning talk as a preview or withdrawing it was
a choice to make only if the main session was accepted, and it was declined, so there is
no main session for the lightning talk to preview. The lightning submission (Sessionize
1366407) stands on its own. Its page read "Your submission is in evaluation." on
2026-12-08 at 00:27 UTC, and co-located notifications are due 2026-12-14.

## Speaker profile

Sessionize takes the bio from the speaker profile. The field sheet had Michael replace it
with the Accenture LearnVantage bio; his current short title is "AI Workforce
Transformation Lead, FDE and AI-Native Programs, Accenture LearnVantage"
(personal-knowledge#60, mrf-knowledge#26). The bio in `abstract/kubecon-eu-2027-session.md`
is the older KodeKloud version; use the profile bio.

## gVisor's CNCF status

The lightning cut's "Open Source Projects Used" field, as entered on 2026-10-18, lists
gVisor under "Open source, not CNCF". CNCF accepted gVisor as a Sandbox project on
2026-09-28 (cncf.io/sandbox-projects/, read 2026-11-23). The field stays as submitted
while the talk is In Evaluation; the dated correction is in talks-knowledge, under talk 5
of `abstracts/kubecon-eu-2027-colocated/sessionize-fields.md` (talks-knowledge#252). The
title and description above do not mention CNCF status. On the stage and on the
scoreboard, gVisor is a CNCF Sandbox project and Kata Containers is not a CNCF project.
