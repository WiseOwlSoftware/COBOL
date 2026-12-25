      *>--- conformance-case
      *> id: table85-value-under-a-group-value
      *> rules: [1985-SR-II.4.2-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: table85-initial-values-ok
      *> source-format: fixed
      *>---
      *> §1985:II.4.2: when the VALUE clause is on the entry defining
      *> the entire table, "lower level entries must not contain VALUE
      *> clauses." The marked entry has one. Fails if the marked line
      *> is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85TV02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SERIES.
           02  FILLER PIC X(3) VALUE "abc".
           02  FILLER PIC X(3) VALUE "def".
           02  FILLER PIC X(3) VALUE "ghi".
       01  WS-SHOWN REDEFINES WS-SERIES.
           02  WS-ROW OCCURS 3.
               03  WS-ONE PIC X.
               03  WS-TWO PIC X(2).
       01  WS-WHOLE VALUE "stuvwx".
           02  WS-PART OCCURS 2.
<<             03  WS-ALL PIC X(3) VALUE "not".
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "SERIES " WS-ONE (1) WS-TWO (1) " "
               WS-ONE (2) WS-TWO (2) " " WS-ONE (3) WS-TWO (3).
           DISPLAY "WHOLE  " WS-ALL (1) " " WS-ALL (2).
           STOP RUN.
