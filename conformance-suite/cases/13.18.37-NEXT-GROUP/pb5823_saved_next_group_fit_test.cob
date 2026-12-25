      *>--- conformance-case
      *> id: pb5823_saved_next_group_fit_test
      *> rules: [GR-13.18.37.4-4, 2014-GR-13.18.37.3-4]
      *> accept: {from: 85}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB5823 - the group after a saved absolute NEXT GROUP integer. §2023:13.18.37.4 GR4a (cite.py: OK; the 2002 text,
      *> 13.16.35.3 GR4 a), the same): LINE-COUNTER is set to FOOTING, "causing a page advance to take place just before any other
      *> non-dummy body group is printed". §1985:XIII.3.10.8 GR3b (cite.py: OK): "If a body group has been presented on the page to which the
      *> report is currently positioned, the RWCS computes a trial sum in a work location", and "If the trial sum is not greater than the body
      *> group's lower limit integer, then the report group is presented on the current page"; only "If no body group has yet been presented on
      *> the page" does the RWCS read the saved integer (§1985:XIII.3.10.8 GR3b second paragraph), and §1985:XIII.3.10.8 GR4b (cite.py: OK)
      *> puts the group on "the line that is obtained by adding the content of LINE-COUNTER and the integer of the first LINE NUMBER clause".
      *> The saved integer places the first group of the next page only if it "was set when the final body group was presented on the preceding
      *> page" (§1985:XIII.3.10.8 GR3b second paragraph, cite.py: OK); "If saved next group integer was not so set, the body group shall be
      *> presented on the page to which the report is currently positioned" (kb/Work PB9540).
      *> DERIVATION. PAGE LIMIT 15, HEADING 1, FIRST DETAIL 3, LAST DETAIL 10, FOOTING 12. DE-A is LINE PLUS 1 NEXT GROUP 8.
      *> GENERATE 1: DE-A prints on line 3 (FIRST DETAIL); NEXT GROUP 8 against line 3: LINE-COUNTER becomes 8. GENERATE 2: 8 + 1 = 9 does not
      *> pass LAST DETAIL 10, DE-A prints on line 9; its NEXT GROUP 8 is not above line 9, so 8 goes into the save location and LINE-COUNTER
      *> is FOOTING, 12. The control K changes to 2: the control footing CF-K is LINE PLUS 0 and prints first (the break).
      *>   COBOL-85: a body group is on page 1, so the trial sum 12 + 0 = 12 is not greater than FOOTING 12 and CF-K prints on page 1, line 12
      *>   (LINE-COUNTER 12). DE-A (LINE PLUS 1) then has trial sum 13, which passes LAST DETAIL 10: the page advances (PAGE-COUNTER 2,
      *>   LINE-COUNTER 0). The final body group of page 1 is CF-K, which has no NEXT GROUP clause and set nothing, so DE-A prints on FIRST DETAIL,
      *>   line 3 (§1985:XIII.3.10.8 GR4b); 3 is less than its NEXT GROUP 8: LINE-COUNTER 8. TERMINATE: CF-K (LINE PLUS 0) has trial sum 8
      *>   and prints on line 8 of page 2: PAGE-COUNTER 2, LINE-COUNTER 8.
      *>   COBOL-2002 and later: the saved integer forces the page advance before CF-K, which prints on line 9 of page 2 (saved 8 + 1), and DE-A
      *>   follows on line 10; the TERMINATE footing discards the saved integer. PAGE-COUNTER 2, LINE-COUNTER 10.
      *> The program shows PAGE-COUNTER and LINE-COUNTER after each statement. Each leg can fail: at COBOL-85 a forced advance, or DE-A placed
      *> after the saved 8, leaves LINE-COUNTER 12 in the third line; from 2002 on a footing that stays on page 1 leaves 8 there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5823T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5823T.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC 9     VALUE 1.
       01  WS-LC   PIC 99.
       01  WS-PC   PIC 99.
       01  WS-PC-E PIC Z9.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RP CONTROL IS WS-K
                PAGE LIMIT 15 LINES HEADING 1 FIRST DETAIL 3
                LAST DETAIL 10 FOOTING 12.
       01  DE-A TYPE DE LINE PLUS 1 NEXT GROUP 8.
           02  COLUMN 1 PIC XX VALUE "DA".
           02  COLUMN 4 PIC 99 SOURCE LINE-COUNTER.
       01  CF-K TYPE CF WS-K LINE PLUS 0.
           02  COLUMN 10 PIC XX VALUE "CF".
           02  COLUMN 13 PIC 99 SOURCE LINE-COUNTER.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRT.
           INITIATE RP.
           GENERATE DE-A. PERFORM SHOW.
           GENERATE DE-A. PERFORM SHOW.
           MOVE 2 TO WS-K.
           GENERATE DE-A. PERFORM SHOW.
           TERMINATE RP. PERFORM SHOW.
           CLOSE PRT.
           STOP RUN.
       SHOW.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "PC " WS-PC-E " LC " WS-LC-E.
