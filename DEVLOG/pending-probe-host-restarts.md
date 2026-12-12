## The session probe names each host restart, its cause, and the sessions it killed (PB7036)

Windows Update restarted the host three times on 2026-12-12 (01:59, 02:02, 09:17). The 01:59 restart killed the loop and
two agents, and the next session's probe said nothing about it: the dead agents' stale locks read as ordinary idle
branches until the owner pointed at the reboot.

`scripts/host_restarts.py` reads the Windows System log over 72 hours. Each boot (6005) is one restart. Its cause is the
process and reason of the restart request (1074), or "unexpected" when the boot logs 6008 or 41. The sessions it killed
are the Claude session transcripts of both accounts (a session's or a subagent's, never a workflow's journal) last
written in the 15 minutes before the host went down whose last turn had not ended, counted once: a window never reaches
back past the previous boot. A transcript whose last message is an assistant reply calling no tool, or a subagent's
delivered structured output, was finished or waiting for input, and is not counted. The probe prints a `restart:` line
per restart after `stops`, with ⛔ on one that killed a session or was unexpected. On the live log it reads 01:59 as
having killed 1 session nobody resumed (the window held 7 files: two workflow journals and four finished sessions), and
02:02 and 09:17 as quiet. Off Windows it prints the boot time and says the causes were not read.

Also: PB4683's duplicate branch worktree-wf_b3f54030-54e-1 (group w20262473a, killed by the same restart) is abandoned in
a PB4683 addendum; PB4683 lands from worktree-agent-afc4e6dd76d48f49d.
