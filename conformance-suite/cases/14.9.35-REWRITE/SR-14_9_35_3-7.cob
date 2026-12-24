      *>--- conformance-case
      *> id: SR-14_9_35_3-7
      *> rules: [SR-14.9.35.3-7, 2014-SR-14.9.33.2-6, DOC-A.4.13-1]
      *> accept: {from: 2014}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:14.9.35.3 SR7 (REWRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITREWR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BFILE ASSIGN TO "BITREWR.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  BFILE.
       01  REC-BITS PIC 1(8) USAGE BIT.
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-TABLE.
           05 WS-TAB PIC 1(8) USAGE BIT OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"00000000" TO WS-TAB(1)
           MOVE B"10100101" TO WS-TAB(2)
           MOVE B"11111111" TO WS-TAB(3)
           OPEN OUTPUT BFILE
           MOVE B"11110000" TO REC-BITS
           WRITE REC-BITS
           CLOSE BFILE
           OPEN I-O BFILE
           READ BFILE
               AT END DISPLAY "NO RECORD"
           END-READ
           IF REC-BITS = B"11110000"
               DISPLAY "ORIGINAL"
           END-IF
           REWRITE FILE BFILE FROM WS-TAB(1 + 1)
           CLOSE BFILE
           OPEN INPUT BFILE
           READ BFILE
               AT END DISPLAY "NO RECORD"
           END-READ
           IF REC-BITS = B"10100101"
               DISPLAY "REWRITTEN"
           ELSE
               DISPLAY "WRONG"
           END-IF
           CLOSE BFILE
           STOP RUN.
