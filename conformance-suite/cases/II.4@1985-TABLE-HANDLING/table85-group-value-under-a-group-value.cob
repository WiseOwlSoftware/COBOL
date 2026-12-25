      *>--- conformance-case
      *> id: table85-group-value-under-a-group-value
      *> rules: [1985-SR-II.4.2-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: table85-initial-values-ok
      *> source-format: fixed
      *>---
      *> §1985:II.4.2: when the VALUE clause is on the entry defining
      *> the entire table, "lower level entries must not contain
      *> VALUE clauses." The marked entry is a group item between
      *> that entry and the elementary items, and has one.
      *> Fails if a compiler looks for the VALUE clause only in the
      *> elementary entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85TV04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SERIES.
           02  FILLER PIC X(3) VALUE "abc".
           02  FILLER PIC X(3) VALUE "def".
           02  FILLER PIC X(3) VALUE "ghi".
       01  WS-SHOWN REDEFINES WS-SERIES.
           02  WS-ROW PIC X(3) OCCURS 3.
       01  WS-WHOLE VALUE "stuvwx".
<<         02  WS-PART OCCURS 2 VALUE "not".
               03  WS-ONE PIC X.
               03  WS-TWO PIC X(2).
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "SERIES " WS-ROW (1) " " WS-ROW (2) " " WS-ROW (3).
           DISPLAY "WHOLE  " WS-PART (1) " " WS-PART (2).
           STOP RUN.
