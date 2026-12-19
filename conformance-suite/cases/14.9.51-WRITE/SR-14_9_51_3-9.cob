      *>--- conformance-case
      *> id: SR-14_9_51_3-9
      *> rules: [SR-14.9.51.3-9]
      *> accept: {from: 2023}
      *> requires: [A.4.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.51.3 SR9 (WRITE statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRBITF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "BITF.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC 1(8) USAGE IS BIT.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ENT PIC 1(8) USAGE IS BIT OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE B"00000000" TO ENT(1)
           MOVE B"10110001" TO ENT(2)
           MOVE B"01001110" TO ENT(3)
           OPEN OUTPUT F1
           WRITE FILE F1 FROM ENT(1 + 1)
           WRITE FILE F1 FROM ENT(3)
           CLOSE F1
           OPEN INPUT F1
           READ F1
               AT END DISPLAY "EOF1"
           END-READ
           IF F1-REC = B"10110001"
               DISPLAY "REC1 OK"
           ELSE
               DISPLAY "REC1 BAD"
           END-IF
           READ F1
               AT END DISPLAY "EOF2"
           END-READ
           IF F1-REC = B"01001110"
               DISPLAY "REC2 OK"
           ELSE
               DISPLAY "REC2 BAD"
           END-IF
           CLOSE F1
           STOP RUN.
