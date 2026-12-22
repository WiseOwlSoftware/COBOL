      *>--- conformance-case
      *> id: 2014-SR-8_4_2_2_2-6
      *> rules: [2014-SR-8.4.2.2.2-6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.2.2 SR6 (Function-identifier). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. FNOPTA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING OPTIONAL X RETURNING R.
           IF X IS OMITTED
               MOVE 1 TO R
           ELSE
               MOVE X TO R
           END-IF
           GOBACK.
       END FUNCTION FNOPTA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROTPAR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION FNOPTA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 3.
       01 B PIC 9 VALUE 5.
       01 N PIC 99.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION SUM (FUNCTION FNOPTA (A) B)
           DISPLAY N
           COMPUTE N = FUNCTION SUM (FNOPTA (A) B)
           DISPLAY N
           COMPUTE N = FUNCTION SUM (FUNCTION FNOPTA A B)
           DISPLAY N
           COMPUTE N = FUNCTION SUM (FUNCTION FNOPTA () A B)
           DISPLAY N
           STOP RUN.
       END PROGRAM PROTPAR.
