# PB7010: the second half, an UNREVIEWED stop is not re-armed when its review comes back CLEAN

Once the report named the finisher's head (b345e4493a), the land lane and the review lane started together on the same tick:
`enqueue.py land` stopped `UNREVIEWED` (exit 11, `land-lane-001619`) because round 5 had not run yet, and round 5 then stamped
CLEAN at that head (`lane-review-train-20261211T130925Z-r5-762`). Nothing re-arms a STOPPED UNREVIEWED branch when the review
it waited for lands at the stopped head, so the train idled for an hour until `land_lane.py rearm` by hand.

The fix belongs with PB7010's: the land lane does not attempt a landing at a head the review lane will review this tick (a
head past the report's review stamp), or an UNREVIEWED stop clears itself when a CLEAN stamp at that head appears. Either way,
one drift test: a CLEAN stamp at an UNREVIEWED-stopped head leaves the branch WAITING TO LAND, not STOPPED.
