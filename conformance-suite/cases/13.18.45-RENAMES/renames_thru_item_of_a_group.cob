      *>--- conformance-case
      *> id: renames_thru_item_of_a_group
      *> rules: [SR-13.18.45.3-3, 2014-SR-13.18.45.2-3,
      *>    2002-SR-13.16.43.2-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of renames-thru-item-below-an-occurs-group-flagged: T
      *> has no OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENSUBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  B PIC X VALUE "B".
           05  T.
               10  C PIC X VALUE "C".
       66  X1 RENAMES B THRU C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
