      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_30-2
      *> rules: [2002-GR-14.5.12.1.5-T14.30, 2014-GR-14.6.12.1.5-T14.40,
      *>    GR-14.6.13.1.6-T13.54]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 30 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-INVALID-KEY CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECIKD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "ECIKRELD"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD REL-FILE.
       01 REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9(4).
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IK-DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-INVALID-KEY.
       IK-PARA.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS(1:18) " " WS-FS.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE
           MOVE 1 TO WS-KEY
           MOVE "RECORD-ONE" TO REL-REC
           WRITE REL-REC
           CLOSE REL-FILE
           OPEN INPUT REL-FILE
           MOVE 5 TO WS-KEY
           READ REL-FILE
               INVALID KEY DISPLAY "PHRASE " WS-FS
           END-READ
           READ REL-FILE
           DISPLAY "CONTINUED " WS-FS
           CLOSE REL-FILE
           STOP RUN.
