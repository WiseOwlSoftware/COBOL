      *>--- conformance-case
      *> id: next_group_of_a_group_that_prints_no_line
      *> rules: [2002-GR-13.16.35.3-2, 2014-GR-13.18.37.3-2,
      *>     GR-13.18.37.4-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.37.4 GR2: "The NEXT GROUP clause modifies the
      *> value of the current report's LINE-COUNTER after the printing
      *> of the last line, if any, of the report group in whose
      *> description the clause appears." D-NONE has no LINE clause.
      *> The one LINE entry of D-OPT is absent while W is "N", and
      *> then "the effect on processing is as though the entry were
      *> omitted" (§2023:13.18.41.4 GR2b). Neither prints a last line,
      *> and "The values of PAGE-COUNTER and LINE-COUNTER are not
      *> affected by the processing of a dummy report group"
      *> (§2023:8.4.3.15.4 GR5).
      *> DERIVATION. D-ONE, the first body group, is on FIRST DETAIL 2
      *> and NEXT GROUP PLUS 2 gives 4. D-NONE and the absent D-OPT
      *> leave 4. With W "Y" D-OPT is on 5, and NEXT GROUP PLUS 3
      *> gives 8.
      *> Fails if the clause adds its integer though no line was
      *> printed (7 and 10), or adds nothing after a line that was.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NGNOLINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "NGNOLINE.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W    PIC X VALUE "N".
       01  N    PIC 99 VALUE 1.
       01  LC-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 25 FOOTING 27.
       01  D-ONE TYPE DE LINE PLUS 1 NEXT GROUP PLUS 2.
           02  COLUMN 1 PIC X VALUE "A".
       01  D-NONE TYPE DE NEXT GROUP PLUS 3.
           02  PIC 99 SOURCE IS N.
       01  D-OPT TYPE DE NEXT GROUP PLUS 3.
           02  LINE PLUS 1 PRESENT WHEN W = "Y".
               03  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D-ONE.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "ONE LINE " LC-E.
           GENERATE D-NONE.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "NO LINE CLAUSE " LC-E.
           GENERATE D-OPT.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "LINE ABSENT " LC-E.
           MOVE "Y" TO W.
           GENERATE D-OPT.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "LINE PRESENT " LC-E.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
