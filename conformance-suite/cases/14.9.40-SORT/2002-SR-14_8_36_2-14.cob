      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-14
      *> rules: [SR-14.9.40.3-14, 2014-SR-14.9.36.2-14,
      *>    2002-SR-14.8.36.2-14]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-14_8_36_2-14-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR14 e). The key of the marked SORT statement,
      *> S, is subordinate to SUB, an entry with an OCCURS clause that
      *> is itself subordinate to the table sorted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRT14.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELEM OCCURS 3 TIMES.
             10 K PIC 9.
             10 SUB OCCURS 2 TIMES.
                15 S PIC 9.
       PROCEDURE DIVISION.
           MOVE ALL "1" TO TBL.
<<         SORT ELEM OF TBL ON ASCENDING KEY S.
           DISPLAY "DONE".
           STOP RUN.
