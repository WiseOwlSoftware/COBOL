## Another arm of the same family: `filter_population.py --self-test` lost to vstest's 90 s host connect

On branch `fable-2-member-collisions` at d3f893e220, gate run `000001-20261210T063341Z` went RED on POST-BUILD
SELF-TESTS alone. `scripts/filter_population.py --self-test` asks vstest (`dotnet test --no-build --list-tests`) what
the built Unit assembly discovers. vstest did not connect to its test host within its fixed 90 s while the host was at
100% CPU under several other gates. The branch changes no file that self-test reads; Conformance and Unit were up to
date and RepoDrift ran 332/332.

That is this note's mechanism. A self-test runs unadmitted beside whole-population gates, and a fixed timeout, here
vstest's connection timeout rather than the hang detector's hour, turns load into a red verdict. The root fix belongs
with the rest of this note: admit the post-build self-tests through the gate slot, or derive their limits from progress
rather than from wall time.
