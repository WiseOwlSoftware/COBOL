- **D-INSPECT-BACKWARD-OVERLAP — matches of INSPECT BACKWARD may share characters.** COBOL-2023 gives INSPECT a scan from
  right to left. The comparison itself still runs to the right: "Matching always takes place starting at the leftmost
  character at the current character position" (§2023:14.9.22.4 GR8), and after a match the scan goes on at the position
  "immediately to the left of the leftmost character position that participated in the match" (GR8 c)). A string of two or
  more characters compared there reaches into the match just made. Other words of GR8 suggest that each character is used
  once. Wise Owl COBOL follows GR8 c), which is also the only reading that gives the results of the first line of the
  standard's example of INSPECT BACKWARD (Annex D.25, example 5). So `INSPECT BACKWARD "AAA" TALLYING N FOR ALL "AA"` counts
  2, where the forward statement counts 1. REPLACING compares with the content the item had when the statement began: ALL "AA"
  BY "XY" in "AAA" gives "XYY". Searches for one character, and for strings that cannot overlap themselves or each other, give
  the same count in both directions.
  <!--maintainers: Pinned by `conformance:wiseowl/cases/14.9.22-INSPECT/inspect_backward_matches_may_overlap` and
  `conformance:cases/14.9.22-INSPECT/pb1152_inspect_backward_leftmost_match_at_current_position`. -->
