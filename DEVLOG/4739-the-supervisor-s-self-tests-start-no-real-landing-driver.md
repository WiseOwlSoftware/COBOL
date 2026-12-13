## Entry 4739 — 2026-12-13 00:40 PST — The supervisor's self-tests start no real landing driver (PB7105)

The adoption test went RED under load: its shared remote-tracking ref moved during case 6. A git trace showed the writer was
a real landing driver that cases 2 and 3 had started in the shared scratch checkout, whose lane tick fetches that ref and can
outlive its case. Twelve of the fourteen orchestrate self-test parts started one. The harness now starts no driver unless a
case asks for one, and the adoption test checks that none started.

