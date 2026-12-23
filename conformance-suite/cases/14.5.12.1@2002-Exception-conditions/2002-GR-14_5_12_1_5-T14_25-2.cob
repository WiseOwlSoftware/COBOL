      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_25-2
      *> rules: [2002-GR-14.5.12.1.5-T14.25, 2014-GR-14.6.12.1.5-T14.35]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 25 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-I-O-AT-END CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATEND2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "ATEND2.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SEQ-FILE.
       01 SEQ-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       AE SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END.
       AE-P.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT SEQ-FILE
           MOVE "ABCD" TO SEQ-REC
           WRITE SEQ-REC
           CLOSE SEQ-FILE
           OPEN INPUT SEQ-FILE
           READ SEQ-FILE
           READ SEQ-FILE
           DISPLAY "FS " FS
           CLOSE SEQ-FILE
           DISPLAY "DONE"
           STOP RUN.
