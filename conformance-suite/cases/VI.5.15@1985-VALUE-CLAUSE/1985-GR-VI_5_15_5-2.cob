      *>--- conformance-case
      *> id: 1985-GR-VI_5_15_5-2
      *> rules: [1985-GR-VI.5.15.5-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: 1985-GR-VI_5_15_5-2-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.5 GR2: "Format 2 can be used only in connection
      *> with condition-names (see page IV-7, Condition-Name). Wherever
      *> the THRU phrase is used, literal-2 must be less than
      *> literal-3."
      *> Literal-2 is greater than literal-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 99 VALUE 5.
<<         88  IN-RANGE VALUE 9 THRU 1.
       PROCEDURE DIVISION.
       P1.
           IF IN-RANGE DISPLAY "IN RANGE" ELSE DISPLAY "OUT OF RANGE".
           MOVE 10 TO WS-NUM.
           IF IN-RANGE DISPLAY "IN RANGE" ELSE DISPLAY "OUT OF RANGE".
           STOP RUN.
