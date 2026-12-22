      *>--- conformance-case
      *> id: 2014-SR-8_4_2_12_2-2-legal
      *> rules: [2014-SR-8.4.2.12.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.12.2 SR2 (Function-address-identifier). An output
      *> test: the program must translate and run at 2014 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PSR2G.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-RES PIC 9(4).
       PROCEDURE DIVISION RETURNING L-RES.
           MOVE 7 TO L-RES
           GOBACK.
       END FUNCTION PSR2G.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. PSR2H.
       DATA DIVISION.
       LINKAGE SECTION.
       01  H-RES PIC 9(4).
       PROCEDURE DIVISION RETURNING H-RES.
           MOVE 8 TO H-RES
           GOBACK.
       END FUNCTION PSR2H.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR2GM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PSR2H
           FUNCTION PSR2G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FP USAGE FUNCTION-POINTER TO PSR2H.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET FP TO ADDRESS OF FUNCTION PSR2G
           IF FP NOT = NULL DISPLAY "OK".
           STOP RUN.
       END PROGRAM PSR2GM.
