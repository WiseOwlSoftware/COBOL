## A job's registration is one step under the record's lock (PB7143)

kb/Work PB7143, built from docs/rearchitecture/DESIGN-landing-pipeline.md section 8.1.

`jobs.update` is the one write of a registered job: under the record's lock it reads the record again, applies the
change and writes it. `jobs.register` was left outside that lock. It read the record and, finding none, created it, so
two starters that registered one id at the same time both created it and the second overwrote the first's fields. The
ids are derived from the subject and its tip, so two starters of one subject do register the same id. `register` now
takes the record's lock around the read and the create.

**The replay.** `test_jobs.py` case_009 holds the record's lock and starts a registration of that id on a thread. The
registration does not return while the lock is held; the test writes the record under the lock and releases it; the
registration then returns that record. The case passed at today's clock and failed its clock proof, with the clock moved
forward 400 days: `coord.locked` reads a lock's age as the Python clock less the lock file's time, so under the shifted
clock the lock the test held read as stale and the waiting registration broke it. The case sets the held lock's time on
the clock it runs at.
