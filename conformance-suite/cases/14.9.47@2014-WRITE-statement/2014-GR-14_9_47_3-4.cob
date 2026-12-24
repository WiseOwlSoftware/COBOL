      *>--- conformance-case
      *> id: 2014-GR-14_9_47_3-4
      *> rules: [2014-GR-14.9.47.3-4]
      *> accept: [2014]
      *> requires: [2014-A.3-37, 2014-A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.47.3 GR4 (WRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R67SP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V ASSIGN TO "r67sp.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD V RECORD IS VARYING FROM 0 TO 10 CHARACTERS.
       01 VR PIC X DYNAMIC LENGTH LIMIT IS 10.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 N PIC 99.
       01 N-E PIC Z9.
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT V
           MOVE "ABCDE" TO VR
           WRITE VR FROM SPACE
           DISPLAY "W1 " FS
           WRITE VR FROM "ABC"
           DISPLAY "W2 " FS
           CLOSE V
           OPEN INPUT V
           READ V
           MOVE FUNCTION LENGTH(VR) TO N
           MOVE N TO N-E
           DISPLAY "R1 " N-E " [" VR "]"
           READ V
           MOVE FUNCTION LENGTH(VR) TO N
           MOVE N TO N-E
           DISPLAY "R2 " N-E " [" VR "]"
           CLOSE V
           STOP RUN.
