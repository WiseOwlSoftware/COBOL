      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-9
      *> rules: [2002-SR-14.8.47.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.2 SR9 (WRITE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRBITS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BIT-FILE ASSIGN TO "BITFILE"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  BIT-FILE.
       01  BIT-REC.
           05  R-BITS PIC 1(8) USAGE BIT.
       WORKING-STORAGE SECTION.
       01  BIT-TAB.
           05  TB PIC 1(8) USAGE BIT OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"00000000" TO TB(1)
           MOVE B"10110001" TO TB(2)
           MOVE B"11111111" TO TB(3)
           OPEN OUTPUT BIT-FILE
           WRITE FILE BIT-FILE FROM TB(1 + 1)
           CLOSE BIT-FILE
           OPEN INPUT BIT-FILE
           READ BIT-FILE
               AT END DISPLAY "NO RECORD"
           END-READ
           IF R-BITS = B"10110001"
               DISPLAY "MATCH"
           ELSE
               DISPLAY "NO MATCH"
           END-IF
           IF R-BITS = TB(3)
               DISPLAY "WRONG ELEMENT"
           ELSE
               DISPLAY "NOT ELEMENT 3"
           END-IF
           CLOSE BIT-FILE
           STOP RUN.
