## The pipeline, redesigned top down and switched over in one integration

The pipeline is redesigned from the owner's requirements (kb/Work PB7203, `docs/rearchitecture/DESIGN-pipeline.md`): every
change enters by one door and reaches `main` only through the pipeline; validation is proportional to the change, by input
keys, so a fix re-runs only what failed and what it touches; every duty has one owner in a registry that refuses an ownerless
duty; one state per subject, one owner per worktree, one host budget and one door to git. The measurement behind it
(`docs/rearchitecture/pipeline/`): 72 duties, of which 20 had no owner and 17 were done by hand after the landing driver
replaced the loop; 580 merges in 14 days by 11 paths; at least 34 gate-hours of repeated work after reds.
