- **D-RW-NEXT-GROUP-SUM-SIZE-CONTROL — Report Writer: the group after a saved NEXT GROUP integer, the time EC-REPORT-SUM-SIZE is raised, and the break test of a numeric CONTROL item**.
  **Choice: PER EDITION, each edition's own text, except (c), which is one rule at every edition, and the sums of several addends in (b).** (a) *the group after a saved NEXT GROUP*: from 2002 the
  integer an absolute NEXT GROUP saved forces a page advance before the next non-dummy body group (§2023:13.18.37.4 GR4a); at `--std 85` that group meets the
  ordinary fit test first (§1985:XIII.3.10.8 GR3b: "If a body group has been presented on the page to which the report is currently positioned, the RWCS computes a trial
  sum"), so a control footing of LINE PLUS 0 at LINE-COUNTER = FOOTING stays on the page, and only a group that fails the test advances the page and reads the saved integer.
  It reads it only when the integer "was set when the final body group was presented on the preceding page" (GR3a, GR3b, GR3c), that is by that group's own NEXT GROUP clause
  (GR6a): after a group that stayed on the page, the group that opens the next page is placed "on the page to which the report is currently positioned", from FIRST DETAIL. The words could
  also be read as asking whether the location held an integer at that time; §1985:XIII.3.16.4 GR4 excludes it, for the clause "refers to the next body group to be presented", and that
  group is the one that stayed. A group that is not presented (no LINE NUMBER clause, or suppressed) is not the final body group and leaves the integer in force. (b) *when a SUM size error is raised*:
  at the addition from 2014 (§2014:13.18.54.3 GR3, §2023:13.18.54.4 GR3: "the EC-REPORT-SUM-SIZE exception condition is set to exist"); at `--std 2002` the addition sets only
  the size error indicator (§2002:13.16.52.3 GR3) and the condition is raised when the entry is presented (GR4), as it is again from 2014. *The sums of several addends (from 2002)*: "the result is the same as when all the addends were summed separately according to the above rules and the results added together"
  (§2023:13.18.54.4 GR9), and the text leaves open what a procedure division statement that alters the counter (GR12) does to the separate sums, and when the results are added together. Here the sum of an addend is the counter that a
  clause of that addend alone would have: a value stored in the counter is where every sum goes on from, and a size error of one of them sets the size error indicator. The results are added together for each use of the counter: when they do not fit its
  digits at that time, the printable item is spaces, a reference to the counter raises the condition (from 2014), and the counter keeps the last content that fitted; later additions that bring the result back into its digits make it good again. At `--std 85` each addend is added into the one
  counter (§1985:XIII.3.19.4 GR9). (c) *a numeric CONTROL item (every edition)*: the break test is the comparison of two numeric operands
  (§1985:XIII.3.7.4 GR3 a; §2023:8.8.4.2.4: "Zero is considered a unique value regardless of the sign"), so a signed zero that changes sign is no break; for a numeric
  control item stored as digits (zoned, packed, or a view of a REDEFINES clause) the number its description gives is compared, not its bytes. <!-- maintainers: In code: (a)
  `ReportGroupPresentation.PresentBody`, `PlaceAfterSavedNextGroup`, `DialectBehavior.SavedNextGroupForcesPageAdvance`; (b) `SumCounters.Accumulate`, `Read`, `SumPresentable`, `SumCounter`,
  `DialectBehavior.SumSizeErrorRaisedAtAddition`; (c) `CobolReport.NumericControlEqual`. Witnesses
  `conformance:cases/13.18.37-NEXT-GROUP/pb5823_saved_next_group_fit_test` (`.85.out` and `.out`), `conformance:cases/XIII.3.10@1985-PRESENTATION-RULES-TABLES/pb9540_saved_next_group_not_set_by_final_group_85`, `conformance:cases/13.18.54-SUM/pb5643_sum_size_error_raise_time` (`.2002.out` and `.out`), `conformance:wiseowl/cases/13.18.54-SUM/sum_counter_altered_or_read_past_its_digits` (`.2002.out` and `.out`) and
  `conformance:cases/13.18.16-CONTROL/pb5782_numeric_control_signed_zero`. -->
