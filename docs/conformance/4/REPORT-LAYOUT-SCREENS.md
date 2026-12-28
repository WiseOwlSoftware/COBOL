---
order: 23
---
> ⚖ **DETERMINATION — the compile-time screens of the report layout rules refuse what no presentation can excuse
> (§2023:13.18.14.3 SR7/SR8, §2023:13.18.35.3 SR6, §2023:13.18.57.4 GR7/GR8)**. Several of these
> rules are stated over a condition only the run can settle, and the standard leaves how a compiler judges them to
> the implementor. Wise Owl COBOL screens a rule only where **every presentation of the program breaks it**, and leaves
> the remainder to the run-time condition the standard pairs with it (EC-REPORT-COLUMN-OVERLAP §2023:13.18.14.4 GR4,
> EC-REPORT-PAGE-WIDTH GR5, EC-REPORT-LINE-OVERLAP §2023:13.18.35.4 GR3, EC-REPORT-PAGE-LIMIT GR2). (1) **"Each subject to a
> different PRESENT WHEN clause"** (SR7, SR8 a), SR6 a)–e)) means each of the two items carries a clause the other does
> not — the entry's own or an enclosing entry's, or a GROUP INDICATE clause, which has "the same effect as a PRESENT
> WHEN clause" (§2023:13.18.28.4 GR1). The standard does not require the clauses to exclude each other, and the
> conditions of two different clauses may both hold: that is how a conforming program reaches the run-time
> conditions above. Where a relative line or item stands depends on which of those before it are present. A rule about the place
> of a line or an item, or of a pair, is therefore refused when it is broken in **every combination of present lines or items that
> holds the one or the two it judges**, so a relative item after two alternatives at one column is legal whichever of
> the two is written first, and the line is as wide as the longest combination makes it <!-- maintainers: `conformance:cases/13.18.14-COLUMN/pb1059_page_columns_width`, `conformance:cases/13.18.14-COLUMN/pb1188_report_nonfatal_raise` -->.
> Two lines **overlap** (SR6 b), §2023:13.18.35.4 GR3) when they have one line number, and two groups of lines when
> a line of one has the number of a line of the other. A group is the lines it prints, not the span from its first to its last: GR7 leaves
> the lines between "unoccupied", so the groups 3, 7 and 5, 6 do not overlap. (§2023:13.18.35.1 calls the lines of a LINE clause "a set of adjacent report lines", which
> favours the span; but GR7 and GR9 let them stand apart, and an "adjacent set of printable items", §2023:13.8.6.2.3, overlaps by column
> position, §2023:13.18.14.4 GR4.) No rule limits GR3 to the lines of one presentation. "When it is printed" can be read as one, but then no
> rule says what a line printed on an occupied line does, and the program would lose a line with no condition to tell it. So a
> group printed twice on a page overlaps itself when a line of the second falls on a line of the first, as LINE 10 followed by LINE 9 does<!-- maintainers: `conformance:cases/13.18.35-LINE/pb9610_overlap_is_of_lines_not_of_the_space_between` -->. Absolute lines out of increasing order are the
> subject of another rule, SR6 a), so with both present a LINE 3 described after a LINE 5 is no overlap: it is printed "on the page at
> that vertical location" (GR7), above the other <!-- maintainers: `conformance:cases/13.18.35-LINE/pb9610_line_above_the_line_before_it` -->. The lines and items compared
> are the ones the description **defines**, in the order it defines them: every repetition of an OCCURS clause (§2023:13.18.38.4
> GR10, "integer-2 distinct report items"), every operand of a multiple LINE clause (§2023:13.18.35.4 GR9) or COLUMN clause. So
> after `LINE 3 OCCURS 3 TIMES STEP 2` (lines 3, 5 and 7) a `LINE 6` is out of order by SR6 a), though it falls between two
> repetitions; the line below the last repetition is legal. Two consecutive repetitions of an entry with a STEP phrase
> are §2023:13.18.38.3 SR26's when they overlap, that is, when they share a line, or on one line a column. They may interleave: a
> STEP 1 over two relative lines three lines apart gives the lines 4 and 7, then 5 and 8, printed in the order of the page<!-- maintainers: `pb9611_interleaved_repetitions_of_relative_lines` -->. Absolute lines and columns that interleave are out of order (SR6 a), §2023:13.18.14.3 SR7),
> and two repetitions further apart that share a line break SR6 b). Different PRESENT WHEN clauses
> excuse that pair too: §2023:13.18.41.4 GR3 takes the clauses "into account when assessing the validity of the arrangement of
> LINE and COLUMN clauses" <!-- maintainers: `pb7850_line_groups_in_order`, `pb7850_step_keeps_repetitions_apart` -->. (2) **The limits of a
> report group (GR7, GR8) that depend on the run** — whether a report heading shares its page with a page heading, whether
> a report heading or footing stands on a page by itself, how far the OR PAGE control headings reach — are taken at the
> WIDEST region they allow: a report heading, page heading and report footing at the HEADING integer and a body group at
> FIRST DETAIL for the upper limit; a report heading, page footing and report footing at the page limit for the lower.
> The limits that do not depend on the run are exact: a page heading's lower limit FIRST DETAIL − 1, a control heading's
> LAST CONTROL HEADING, a detail's LAST DETAIL, a control footing's FOOTING, a page footing's upper limit FOOTING + 1.
> **At run time a body group that passes its lower limit sets EC-REPORT-PAGE-LIMIT**, not only one that passes the page limit
> (§2023:13.18.35.4 GR2, "each report group shall be described such that it may be printed on one page"). The page fit of a body group is measured
> against that limit (GR4 c), so a detail of six relative lines with FIRST DETAIL 2, LAST DETAIL 5 and PAGE LIMIT 8 fits no page, although the page has room for lines
> 6 and 7: LAST DETAIL is "the last line position on which any line of a detail may be printed" (§2023:13.18.39.4 GR2 f), and each group is
> "confined within" its regions (GR1). COBOL-85 makes the same rule a syntax rule (§1985:XIII.3.8.3 SR9), and the group is refused there. With checking off the results
> are undefined, and the lines are printed where they fall. A report heading or page heading that runs into the lines of the body groups has no
> page-fit test; its lines and theirs overlap, which is EC-REPORT-LINE-OVERLAP (§2023:13.18.35.4 GR3)<!-- maintainers: `conformance:wiseowl/cases/13.18.35-LINE/pb9866_body_groups_past_their_lower_limits` -->.
> (3) **SR8 c) and SR6 d)** ("shall not cause the page width / the lower limit to be exceeded unless each of them is
> subject to a different PRESENT WHEN clause, in which case this rule applies only to the largest of them") are asked
> of the tail of the line or group — the relative items after the last absolute one. The tail is judged one alternative at a time: items subject to no clause, or to one and the same, count
> together, and of items each subject to a different clause one counts with them, the largest. So a conditional item before one without
> a clause is refused when the two together pass the limit. "The rules preventing trailing relative printable items in the line from exceeding the page width are not
> applied to items associated with absent data items" (§2023:13.18.41.4 GR3 f, and GR3 c for the lines), so alternatives are
> not added up, and a presentation that holds two of them and is too long is left to the run. SR6 d) is asked of a group whose last absolute line is
> unconditional, as its text says ("one or more absolute lines, not subject to any PRESENT WHEN clause"). (4) **The default FIRST DETAIL** (§2023:13.18.39.4 GR3 b: the HEADING integer, 1 when HEADING is
> omitted) is the integer the page heading's lower limit and the body groups' upper limit read, so `PAGE LIMIT 10 LINES`
> with `TYPE PH LINE 1` is refused: the page heading must terminate before FIRST DETAIL (GR2 d), and with the default
> there is no line before it. (5) **The FIRST line of a relative heading or footing, and the reach of a relative page or
> report footing** (§2023:13.18.39.4 GR2 a), c), g)): where §2023:13.18.35.4 GR5 b puts a relative first line is a
> number the description fixes (HEADING + integer-2 − 1 for a report heading and a page heading with no report heading
> before it; FOOTING + integer-2 for a page footing and a report footing with no page footing before it; the previous
> line plus integer-2 otherwise, which only moves it LOWER), so a first line that GR5 b prints above the HEADING integer
> or not after the FOOTING integer — in practice a `LINE PLUS 0` — and a relative page or report footing whose last line
> is past the page limit are refused: they leave the region on every page. A line that is first only when a PRESENT WHEN clause
> takes the line above it away is left to the run, and a clause of the level 01 entry, which takes the whole group away or leaves it, changes nothing. A report footing whose first LINE clause is
> the bare `ON NEXT PAGE` is on a page by itself and starts at the HEADING integer (GR7 f), as the run-time engine
> places it. <!-- maintainers: Pinned by `conformance:cases/*/pb1270-*-relative-*`, `conformance:cases/13.18.39-PAGE/pb1270_report_relative_first_boundaries`,
> `conformance:cases/*/pb1222-*`, `conformance:cases/*/pb1270-*`, `conformance:cases/13.18.35-LINE/pb1270_report_page_region_boundaries`
> and `conformance:cases/13.15-Report-group-description/pb1222_report_arrangement_present_when`. The mechanism is in `docs/REPORT_WRITER_DESIGN.md` (the
> ARRANGEMENT rules bullet). -->
