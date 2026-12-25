      *>--- conformance-case
      *> id: table85-initial-values-ok
      *> rules: [1985-SR-II.4.2-1, 1985-SR-II.4.2-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:II.4.2: a table may be described "as a series of
      *> separate data description entries all subordinate to the same
      *> group item, each of which specifies the value of an element",
      *> and "The hierarchical structure of the table is then shown by
      *> use of the REDEFINES entry"; or a VALUE clause on "the entry
      *> defining the entire table" initializes all of it. The
      *> occurrences have the letters of their places. Fails if the
      *> VALUE clauses do not initialize a table, or if the entries of
      *> the hierarchy do not lie over them. It is the control of
      *> table85-value-under-redefines and table85-value-under-a-group-
      *> value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85TV00.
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
               03  WS-ALL PIC X(3).
       PROCEDURE DIVISION.
       P-1.
           DISPLAY "SERIES " WS-ONE (1) WS-TWO (1) " "
               WS-ONE (2) WS-TWO (2) " " WS-ONE (3) WS-TWO (3).
           DISPLAY "WHOLE  " WS-ALL (1) " " WS-ALL (2).
           STOP RUN.
