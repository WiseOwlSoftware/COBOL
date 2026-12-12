## Entry 4699 — 2026-12-11 23:55 PST — The review lane counts a finisher's work as published when origin holds it under later commits

After the review lane's finisher for PB7017 ended, the landing lane merged main into the branch and stamped its DEVLOG
entry, so origin stood two commits past the finisher's end head. The review lane read that relation correctly as
BEHIND, but `publish` resolved only PUSHED and UNPUBLISHED, so it held the branch as a conflict whose commits were not
on origin. Account 1 reported the false hold (kb/Work PB7018). `publish` now resolves BEHIND as published; DIVERGED
and UNKNOWN still hold. A new case of the review lane self-test fails without the change.

The status line's NOT ON ORIGIN note read the same relation with its own copy of the published states, so it would
have kept printing BEHIND as unpublished. Both now read one property, `Publication.published`, and a second self-test
case checks the status line and that every state reads the same in both.

