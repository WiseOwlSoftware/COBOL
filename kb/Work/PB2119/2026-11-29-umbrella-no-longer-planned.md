## 2026-11-29 - the planner stops offering this umbrella (wave 20262200 group D)

Wave 20262200 group D was the third group made of this note alone (after waves 20262147 D and 20262172 C). The note still
names no site, so it still holds no deletable item: its work is its member notes (`cluster: ["PB2119"]`, 99 open on
4c9dbe7e4b), each its own Delete wave. Every member is worked under `-Cluster PB2119`, not under PB1754.

Rather than return empty a third time, the group landed the root fix, kb/Work PB6129. `work.waiting_on` now holds a
campaign umbrella (a lead whose own `cluster` does not name itself) while its campaign has open members. On this branch,
`python scripts/spec/work.py next --cluster PB1754` reports `PB2119 ... waiting on cluster PB2119: 99 open member(s)`. The
planner no longer dispatches the note. It becomes ready when its last member lands, and then it lands itself.

`status` stays `open`, as the owner set it on 2026-11-24. No hold changes.

**Sites:** none of its own. The diff of this group serves PB6129 (its `**Sites:**` paragraph is in
`kb/Work/PB6129/2026-11-29-landed-umbrella-waits.md`).
