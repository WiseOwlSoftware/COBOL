      *>--- conformance-case
      *> id: 2014-GR-14_6_2_1_2_1-p4
      *> rules: [2014-GR-14.6.2.1.2.1-p4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.6.2.1.2.1 p4 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r32 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBMAIN.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "DBSUB"
           STOP RUN.
       END PROGRAM DBMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBSUB IS INITIAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           PROGRAM COLLATING SEQUENCE FOR NATIONAL IS NQ.
       SPECIAL-NAMES.
           ALPHABET NQ FOR NATIONAL IS N"Q" N"Z".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S-LOW PIC N VALUE LOW-VALUE.
       PROCEDURE DIVISION.
           IF S-LOW = N"Q" DISPLAY "NAT Q"
           ELSE DISPLAY "NAT OTHER" END-IF
           GOBACK.
       END PROGRAM DBSUB.
