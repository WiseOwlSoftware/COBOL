      *>--- conformance-case
      *> id: renames-dynamic-capacity-table-in-range-ok
      *> rules: [SR-13.18.45.3-8, 2014-SR-13.18.45.2-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of renames-dynamic-capacity-table-in-range: T is a
      *> table of three elements.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENDCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(2) VALUE "AB".
           05  T PIC X OCCURS 3.
           05  C PIC X(2) VALUE "CD".
       66  X1 RENAMES A THRU C.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
