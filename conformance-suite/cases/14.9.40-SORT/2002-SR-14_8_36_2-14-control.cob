      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-14-control
      *> rules: [SR-14.9.40.3-14, 2014-SR-14.9.36.2-14,
      *>    2002-SR-14.8.36.2-14, 2002-SR-14.8.36.2-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of 2002-SR-14_8_36_2-14: no entry between the table and
      *> the key has an OCCURS clause, and the name of the table is
      *> qualified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRT14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM OCCURS 3 TIMES.
             10 K PIC 9.
             10 SUB.
                15 S PIC 9.
       PROCEDURE DIVISION.
           MOVE ALL "1" TO TBL.
           SORT ELEM OF TBL ON ASCENDING KEY S.
           DISPLAY "DONE".
           STOP RUN.
