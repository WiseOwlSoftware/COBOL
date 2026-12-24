      *>--- conformance-case
      *> id: 2014-SR-14_9_33_2-8
      *> rules: [2014-SR-14.9.33.2-8]
      *> accept: [2014]
      *> requires: [2014-A.3-26, 2014-A.3-29]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.33.2 SR8 (REWRITE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r20 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RW8A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RW8Ab.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT G ASSIGN TO "RW8An.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 RB PIC 1(8) BIT.
       FD G.
       01 RN PIC N(2).
       WORKING-STORAGE SECTION.
       01 ZZ PIC X.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F G
           MOVE B"00000000" TO RB
           WRITE RB
           MOVE N"ab" TO RN
           WRITE RN
           CLOSE F G
           OPEN I-O F G
           READ F AT END CONTINUE END-READ
           REWRITE RB FROM FUNCTION BOOLEAN-OF-INTEGER(5 8)
           READ G AT END CONTINUE END-READ
           REWRITE RN FROM FUNCTION NATIONAL-OF("cd")
           CLOSE F G
           OPEN INPUT F G
           READ F AT END CONTINUE END-READ
           IF RB = B"00000101"
               DISPLAY "BOOLEAN"
           ELSE
               DISPLAY "WRONG"
           END-IF
           READ G AT END CONTINUE END-READ
           IF RN = N"cd"
               DISPLAY "NATIONAL"
           ELSE
               DISPLAY "WRONG"
           END-IF
           CLOSE F G
           STOP RUN.
