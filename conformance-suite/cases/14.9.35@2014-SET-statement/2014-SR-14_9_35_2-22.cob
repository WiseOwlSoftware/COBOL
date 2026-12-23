      *>--- conformance-case
      *> id: 2014-SR-14_9_35_2-22
      *> rules: [2014-SR-14.9.35.2-22]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.2 SR22 (SET statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PRA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PRB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRC IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC X(4).
       01 L-Y PIC X(4).
       PROCEDURE DIVISION USING L-X L-Y.
       END PROGRAM PRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR22D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PRA
           PROGRAM PRB
           PROGRAM PRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA IS TYPEDEF USAGE PROGRAM-POINTER TO PRA.
       01 TB IS TYPEDEF USAGE PROGRAM-POINTER TO PRB.
       01 PA TYPE TA.
       01 PB TYPE TB.
       PROCEDURE DIVISION.
           SET PB TO ADDRESS OF PROGRAM PRB
           SET PA TO PB
           IF PA = NULL DISPLAY "NULL" ELSE DISPLAY "SET".
           STOP RUN.
       END PROGRAM SR22D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PRB.
