      *>--- conformance-case
      *> id: 2002-GR-13_16_53_3-10
      *> rules: [2002-GR-13.16.53.3-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.53.3 GR10 (SYNCHRONIZED clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires.
      *> UNDECIDED: the confirmation pass asked whether the text decides
      *> the outcome: What implementor-specified rules govern how a file
      *> record's alignment affects SYNCHRONIZED elementary items, and
      *> with what observable effect such as record length or slack
      *> bytes? Placed from the audit's draft, its confirmation
      *> UNDECIDED by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYNCF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "SYNCF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-A    PIC X.
           05  F1-B    PIC S9(9) COMP SYNCHRONIZED.
           05  F1-C    PIC X(3).
       WORKING-STORAGE SECTION.
       01  W-B         PIC 9(9).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1
           MOVE "A" TO F1-A
           MOVE 123456789 TO F1-B
           MOVE "XYZ" TO F1-C
           WRITE F1-REC
           CLOSE F1
           MOVE SPACES TO F1-A
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY F1-A
           MOVE F1-B TO W-B
           DISPLAY W-B
           DISPLAY F1-C
           CLOSE F1
           STOP RUN.
