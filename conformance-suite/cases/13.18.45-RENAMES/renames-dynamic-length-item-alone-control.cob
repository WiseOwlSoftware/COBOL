      *>--- conformance-case
      *> id: renames-dynamic-length-item-alone-control
      *> rules: [SR-13.18.45.3-8, 2014-SR-13.18.45.2-8]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The control of renames-dynamic-length-item-alone: the item of
      *> dynamic length is not in the range, which is A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10RDLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC X(2) VALUE "AB".
           05  D PIC X DYNAMIC LENGTH.
       66  X1 RENAMES A.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X1
           STOP RUN.
