      *>--- conformance-case
      *> id: pb1260-table-needs-eight-subscripts-control
      *> rules: [2002-SR-13.16.36.2-9, 2014-SR-13.18.38.2-10,
      *>    SR-13.18.38.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb1260-table-needs-eight-subscripts: the same
      *> program without the violation. A8 needs seven subscripts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCSEVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          02 A1 OCCURS 2.
           03 A2 OCCURS 2.
            04 A3 OCCURS 2.
             05 A4 OCCURS 2.
              06 A5 OCCURS 2.
               07 A6 OCCURS 2.
                08 A7 OCCURS 2.
<<               09 A8 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
