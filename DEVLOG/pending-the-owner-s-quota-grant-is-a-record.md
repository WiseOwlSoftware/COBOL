## The owner's quota grant is a record with an expiry, and the one statement of borrowed days

kb/Work PB7135, built from docs/rearchitecture/DESIGN-landing-pipeline.md section 9.5, which is new.

**Before.** Borrowed days were an argument passed down through the processes: the supervisor's `-BorrowDays`, `ensure
--borrow-days`, the review tick's, the planner's, budget.py's and the R2 tools' `--borrow-days`. The landing driver
honoured a supervisor's days only while that supervisor held the loop's lock. On 2026-12-13 the run record at
21:53:26Z showed the mythos lane in OBSERVE, `account1's quota is above the line (hold-day)`: account 1 was at about
30 % of its week on day 1, against a line of 14.3 %. The owner had said "You are allowed to exceed quota to complete all
this work", but account 1 runs no supervisor, so no process carried that allowance. A hand loop passing
`--borrow-days 3` to each tick kept the lane acting.

**The record.** `<coord>/quota-grants.json` is append-only. A GRANT is `{account, days 1-6, expires_at, set_at, set_by,
owner_words}`, and an END is `{account, days 0, set_at, set_by, why}`. For an account at a given time, the newest of its
entries already set decides alone. A grant is in force until its expiry, and an older grant never revives.

**One reader.** `budget.grant_in_force` reads the record. A missing file means no grant, said nowhere. A file it cannot
read, or a malformed entry, means no grant, and the output says what is wrong. `budget.current` reads the grant of the
account it estimates, so every reader of the quota sees the same line: the driver, each lane's own tick, the
supervisor's gate, `plan_wave.py --from-budget` and the R2 tools. A grant moves the day line only; the weekly cap and the
session stops stand. budget.py's line names the grant, who set it, the owner's words and the plan's line beside it.

**The verb.** `landing_driver.py grant --account NAME --days N --expires ISO --by WHO --owner-words TEXT` records a
grant, and `grant --account NAME --end --by WHO [--why TEXT]` ends one. It refuses an unknown account, days outside 1
to 6, an expiry with no zone or not after now, an empty `--by`, and a grant with no owner's words. Each refusal exits 2
with one line and writes nothing. A recorded entry prints budget.py's line and wakes the driver.

**What the lanes say.** A lane that ACTs by a grant says so in the cycle's line and its run record. An OBSERVE for the
quota says which case holds:
- no owner's grant is in force;
- the grant expired, and when;
- the grants file has a problem;
- the grant is in force and its line is still passed.

`landing_driver.py status` and the health line print each lane's grant from the record, so they are right with no
driver running. A grants file problem stops the health line.

**Deleted.** `-BorrowDays`, every `--borrow-days`, `Settings.borrow_days` and the `{BORROW_DAYS}` placeholder of the
wave unit. A supervisor started with `-BorrowDays` now fails as an unknown parameter.

**The supervisor's restart.** A supervisor started with `-BorrowDays` restarts in place when it adopts this change,
into a script that no longer declares the parameter. An advanced script refuses an unknown parameter and never
starts, and the predecessor has already released the lock, so the loop would end. `Restart-Supervisor` now hands the
successor only the arguments its param block declares and says the rest, so deleting a parameter ends no loop.

**Witnesses.** These fail on the base:
- test_budget.py section 9 replays the incident's figures.
- test_landing_driver.py cases 300 to 320:
  - the lane above its line acts by a planted grant through the real `quota_decision`, and observes once it expires;
  - the verb's refusals;
  - `ensure` without the flag.
- test_lane_health.py case 090.
- test_orchestrate_prompt.ps1 4c: a planted grant reaches the wave unit's own budget reading.
- test_orchestrate_adopt.ps1 case 7: the successor starts without the argument it declares no parameter for.
