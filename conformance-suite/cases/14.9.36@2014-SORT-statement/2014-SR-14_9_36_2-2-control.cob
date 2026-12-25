      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-2-control
      *> rules: [2014-SR-14.9.36.2-2, 2002-SR-14.8.36.2-2,
      *>    SR-14.9.40.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_36_2-2: A-AN defines an
      *> alphanumeric collating sequence, C before B before A, and the
      *> table is sorted by it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR2TBLC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET N-NAT FOR NATIONAL IS NATIVE
           ALPHABET A-AN IS "CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO E (1)
           MOVE "C" TO E (2)
           MOVE "B" TO E (3)
           SORT E ON ASCENDING KEY E COLLATING SEQUENCE IS A-AN
           DISPLAY "T=" T
           STOP RUN.
