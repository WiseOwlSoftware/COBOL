      *>--- conformance-case
      *> id: 2002-SR-14_8_33_2-7
      *> rules: [2002-SR-14.8.33.2-7]
      *> accept: [2002]
      *> requires: [2002-B.3-16, 2002-B.3-19]
      *> source-format: fixed
      *>---
      *> §2002:14.8.33.2 SR7 (REWRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWBIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BITF ASSIGN TO "BITFILE"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  BITF.
       01  REC.
           05  RB PIC 1(8) USAGE BIT.
       WORKING-STORAGE SECTION.
       01  BT.
           05  BE PIC 1(8) USAGE BIT OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"00000000" TO BE(1)
           MOVE B"10100101" TO BE(2)
           MOVE B"11111111" TO BE(3)
           OPEN OUTPUT BITF
           MOVE B"00000000" TO RB
           WRITE REC
           CLOSE BITF
           OPEN I-O BITF
           READ BITF
               AT END DISPLAY "NO RECORD"
           END-READ
           REWRITE FILE BITF FROM BE(1 + 1)
           CLOSE BITF
           OPEN INPUT BITF
           READ BITF
               AT END DISPLAY "NO RECORD"
           END-READ
           IF RB = B"10100101"
               DISPLAY "REWRITTEN"
           ELSE
               DISPLAY "WRONG"
           END-IF
           CLOSE BITF
           STOP RUN.
