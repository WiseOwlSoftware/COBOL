      *>--- conformance-case
      *> id: 2014-GR-8_4_2_12_3-2
      *> rules: [2014-GR-8.4.2.12.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.12.3 GR2 (Function-address-identifier). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PGR2F AS "PGR2X".
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-RES PIC 9(4).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 7 TO L-RES
           GOBACK.
       END FUNCTION PGR2F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGR2M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PGR2P AS "PGR2X".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FQ USAGE FUNCTION-POINTER TO PGR2P.
       01  R PIC 9(4).
       01  R-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET FQ TO ADDRESS OF FUNCTION PGR2P
           IF FQ = NULL
              DISPLAY "NULL"
           ELSE
              MOVE FUNCTION FQ () TO R
              MOVE R TO R-E
              DISPLAY "RESULT" R-E
           END-IF
           STOP RUN.
       END PROGRAM PGR2M.
