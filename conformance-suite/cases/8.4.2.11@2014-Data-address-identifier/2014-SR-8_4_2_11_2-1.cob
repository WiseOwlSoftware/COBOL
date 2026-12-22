      *>--- conformance-case
      *> id: 2014-SR-8_4_2_11_2-1
      *> rules: [2014-SR-8.4.2.11.2-1]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.4.2.11.2 SR1 (Data-address-identifier). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r6 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MI PIC X(4) VALUE "KKKK".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PSR1S" USING MI
           STOP RUN.
       END PROGRAM PSR1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSR1S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PSR1.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  FREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WI PIC X(4) VALUE "WWWW".
       01  P USAGE POINTER.
       01  B PIC X(4) BASED.
       LOCAL-STORAGE SECTION.
       01  LI PIC X(4) VALUE "LLLL".
       LINKAGE SECTION.
       01  KI PIC X(4).
       PROCEDURE DIVISION USING KI.
       K1.
           OPEN OUTPUT F1
           MOVE "FFFF" TO FREC
           SET P TO ADDRESS OF FREC
           SET ADDRESS OF B TO P
           DISPLAY "F " B
           CLOSE F1
           SET P TO ADDRESS OF WI
           SET ADDRESS OF B TO P
           DISPLAY "W " B
           SET P TO ADDRESS OF LI
           SET ADDRESS OF B TO P
           DISPLAY "L " B
           SET P TO ADDRESS OF KI
           SET ADDRESS OF B TO P
           DISPLAY "K " B
           GOBACK.
       END PROGRAM PSR1S.
