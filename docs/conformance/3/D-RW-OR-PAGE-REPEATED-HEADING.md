- **D-RW-OR-PAGE-REPEATED-HEADING — Report Writer: what the repeated printing of an OR PAGE control heading does besides printing its lines, and
  where the next group goes when the heading's NEXT GROUP clause leaves it no room (2002, 2014 and 2023)**.
  §2023:13.18.57.4 GR6 c): "The OR PAGE phrase causes the associated control heading to be printed in addition after each page advance". The rules that
  say what follows from a printing except none: "The NEXT GROUP clause modifies the value of the current report's LINE-COUNTER after the printing of the
  last line, if any, of the report group in whose description the clause appears" (§2023:13.18.37.4 GR2). The 2002 and 2014 texts are the same
  (13.16.55.3 GR6 and 13.16.35.3 GR2; 13.18.57.3 GR6 and 13.18.37.3 GR2).
  **(a) The sum counters.** A sum counter is reset "at the end of the processing of the report group in which it is printed" (§2023:13.18.54.4 GR2), and an
  entry of the heading is added into another counter "when the report group description containing data-name-1 is processed" (GR7 a). The standard does
  not define "processed", and does not say in so many words that the repeated printing is one. **Pinned choice: it is.** The heading prints the counter
  each time; §2023:13.18.35.4 GR8 counts the NEXT GROUP clause, which GR2 above ties to every printing, among the acts done "Before processing of the report
  group is concluded"; and a page heading, which a page advance prints in the same way, is processed on each page. So the counter a repeated heading
  printed starts again from zero, a page or report footing that sums it receives each amount once, and a USE BEFORE REPORTING procedure of the heading
  runs. A program that wants a running total writes the RESET phrase.
  **(b) No room for the group the page was advanced for.** The clause can leave that group no place on the new page: NEXT GROUP NEXT PAGE and a
  relative integer-2 that reaches FOOTING set LINE-COUNTER to the FOOTING integer (§2023:13.18.37.4 GR4 b, c), and an absolute integer-1 that the heading's
  last line has reached asks for one more page advance "just before any other non-dummy body group is printed" (GR4 a). Read to the letter the group is
  printed below its lower limit, or the page advances again, to a page with the same heading and the same request, without end. **Pinned choice: when a
  group of relative lines does not fit after the lines the clause leaves blank, it is printed directly after the repeated heading, and a repeated heading
  puts nothing into the save location.** NEXT GROUP NEXT PAGE on such a heading therefore gives it a page of its own at the first GENERATE and at a
  control break, and the details follow it on the next page. The WITH RESET phrase acts at each printing (GR6).
  **(c) A repeated heading that prints past the save location.** After the page advance a saved integer-1 forces, a group of relative lines starts "on the
  next line following the line number in the save location" (§2023:13.18.37.4 GR4 a 3). **Pinned choice, for the one case where the repeated heading has
  printed on that line (its last line is past the saved integer-1): the group is placed after the heading by the ordinary rule** (§2023:13.18.35.4 GR5 b 3);
  §2023:13.18.57.4 GR7 d) 3. gives a detail the line following the last line of the OR PAGE heading as its upper limit. A heading that ends on the saved line
  or before it is no conflict, and GR4 a 3 applies as written: the group starts on the line after the save location, whatever its integer-2 is and wherever
  the heading's own NEXT GROUP clause left LINE-COUNTER.
  In code: `ReportGroupPresentation.PresentBody`, `ApplyNextGroup`, `PlaceAfterSavedNextGroup`. Witnesses:
  `conformance:cases/13.18.37-NEXT-GROUP/pb9110_or_page_heading_next_group` (the rule),
  `conformance:cases/13.18.37-NEXT-GROUP/pb9110_saved_next_group_after_repeated_heading` (GR4 a where there is no conflict), `conformance:wiseowl/cases/13.18.54-SUM/pb9110_or_page_heading_sum_reset` (a) and
  `conformance:wiseowl/cases/13.18.57-TYPE/pb9110_or_page_heading_no_room` (b, c).
