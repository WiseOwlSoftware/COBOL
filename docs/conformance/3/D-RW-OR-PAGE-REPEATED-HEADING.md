- **D-RW-OR-PAGE-REPEATED-HEADING — Report Writer: what the repeated printing of an OR PAGE control heading does besides printing its lines, and
  where the next group goes when the heading's NEXT GROUP clause leaves it no room (2002, 2014 and 2023)**.
  §2023:13.18.57.4 GR6 c): "The OR PAGE phrase causes the associated control heading to be printed in addition after each page advance". The rules that
  say what follows from a printing except none: "The NEXT GROUP clause modifies the value of the current report's LINE-COUNTER after the printing of the
  last line, if any, of the report group in whose description the clause appears" (§2023:13.18.37.4 GR2). The 2002 and 2014 texts are the same
  (13.16.55.3 GR6 and 13.16.35.3 GR2; 13.18.57.3 GR6 and 13.18.37.3 GR2).
  **(a) The sum counters.** A sum counter is reset "at the end of the processing of the report group in which it is printed" (§2023:13.18.54.4 GR2), and an
  entry of the heading is added into another counter "when the report group description containing data-name-1 is processed" (GR7 a). The standard does
  not define "processed", and does not say in so many words that the repeated printing is one. **Choice: it is.** The heading prints the counter
  each time; §2023:13.18.35.4 GR8 counts the NEXT GROUP clause, which GR2 above ties to every printing, among the acts done "Before processing of the report
  group is concluded"; and a page heading, which a page advance prints in the same way, is processed on each page. So the counter a repeated heading
  printed starts again from zero, a page or report footing that sums it receives each amount once, and a USE BEFORE REPORTING procedure of the heading
  runs. A program that wants a running total writes the RESET phrase.
  **(b) No room for the group the page was advanced for.** The clause can leave that group no place on the new page: NEXT GROUP NEXT PAGE and a
  relative integer-2 that reaches FOOTING set LINE-COUNTER to the FOOTING integer (§2023:13.18.37.4 GR4 b, c), and an absolute integer-1 that the heading's
  last line has reached asks for one more page advance "just before any other non-dummy body group is printed" (§2023:13.18.37.4 GR4 a). Read to the letter the group is
  printed below its lower limit, or the page advances again, to a page with the same heading and the same request, without end. **Choice: when a
  group of relative lines does not fit after the lines the clause leaves blank, it is printed directly after the repeated heading, and a repeated heading
  puts nothing into the save location.** NEXT GROUP NEXT PAGE on such a heading therefore gives it a page of its own at the first GENERATE and at a
  control break, and the details follow it on the next page. The WITH RESET phrase acts at each printing (GR6).
  **(c) The save location and the repeated heading.** A body group with an absolute NEXT GROUP clause that LINE-COUNTER has passed saves integer-1, and
  the page advance it forces prints the OR PAGE heading again before the group that comes next. The clause "will affect the location of the next non-dummy
  body group, at the time that it is printed" (§2023:13.18.37.4 GR4 a), and the text was not reconciled with OR PAGE: it does not say which of the two groups is
  the next one. Both readings have a clause.
  - *The group the page was advanced for.* The heading is printed at its ordinary place, FIRST DETAIL, and the group on the line after the saved integer.
  - *The repeated heading.* A control heading is a body group, it is the first one printed after the save, and the rules for the first line of a body
    group are modified by "the immediately preceding body group's description" (§2023:13.18.35.4 GR4), which for the group after the heading is the
    heading's. The heading then starts on the line after the saved integer and the group follows it by its own LINE clause, after a further page advance if
    it no longer fits.

  With FIRST DETAIL 3, a heading of two lines, a saved integer 4 and a detail of LINE PLUS 2, the first reading prints the heading on 3 and 4 and the detail
  on 5, the second the heading on 5 and 6 and the detail on 8.
  **Choice: the group the page was advanced for.** §2023:13.18.35.4 GR4 says of the group whose page fit was unsuccessful that a page advance takes place
  and "the body group becomes the first body group on the new page", which does not count the repeated heading, printed only because
  that page advance took place (§2023:13.18.57.4 GR6 c). And the page advance of §2023:13.18.37.4 GR4 a, "just before any other non-dummy body group is printed", is taken for that group, whose
  place the save location is there to set.
  A group of relative lines so starts "on the next line following the line number in the save location" (GR4 a 3), whatever its integer-2 is and wherever the
  heading's own NEXT GROUP clause left LINE-COUNTER. **In the one case where the repeated heading has printed on that line (its last line is past the
  saved integer-1), the group is placed after the heading by the ordinary rule** (§2023:13.18.35.4 GR5 b 3); §2023:13.18.57.4 GR7 d) 3. gives a detail the
  line following the last line of the OR PAGE heading as its upper limit.
  <!-- maintainers: In code: `ReportGroupPresentation.PresentBody`, `ApplyNextGroup`, `PlaceAfterSavedNextGroup`. Witnesses:
  `conformance:cases/13.18.37-NEXT-GROUP/pb9110_or_page_heading_next_group` (the rule),
  `conformance:cases/13.18.37-NEXT-GROUP/pb9110_saved_next_group_after_repeated_heading` (what both readings of (c) give),
  `conformance:wiseowl/cases/13.18.37-NEXT-GROUP/pb9110_saved_next_group_heading_not_counted` (c), `conformance:wiseowl/cases/13.18.54-SUM/pb9110_or_page_heading_sum_reset` (a) and
  `conformance:wiseowl/cases/13.18.57-TYPE/pb9110_or_page_heading_no_room` (b, c). -->
