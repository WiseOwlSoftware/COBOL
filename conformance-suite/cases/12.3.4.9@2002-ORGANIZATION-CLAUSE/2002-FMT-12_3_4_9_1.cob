      *>--- conformance-case
      *> id: 2002-FMT-12_3_4_9_1
      *> rules: [2002-FMT-12.3.4.9.1, 2014-FMT-12.4.4.1, 2002-FMT-12.3.4.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.9.1 (ORGANIZATION clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 pilot by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORGBARE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "ORGBSQ.DAT"
               SEQUENTIAL.
           SELECT RLF ASSIGN TO "ORGBRL.DAT"
               RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
           SELECT IXF ASSIGN TO "ORGBIX.DAT"
               INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IXK.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF.
       01  SQR PIC X(4).
       FD  RLF.
       01  RLR PIC X(4).
       FD  IXF.
       01  IXR.
           05 IXK PIC X(2).
           05 IXD PIC X(2).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SQF RLF IXF.
           MOVE "SEQ1" TO SQR. WRITE SQR.
           MOVE 3 TO RK. MOVE "REL3" TO RLR.
           WRITE RLR INVALID KEY DISPLAY "BAD".
           MOVE "K1" TO IXK. MOVE "IX" TO IXD.
           WRITE IXR INVALID KEY DISPLAY "BAD".
           CLOSE SQF RLF IXF.
           OPEN INPUT SQF RLF IXF.
           READ SQF AT END DISPLAY "EOF".
           DISPLAY SQR.
           MOVE 3 TO RK.
           READ RLF INVALID KEY DISPLAY "NOREC".
           DISPLAY RLR.
           MOVE "K1" TO IXK.
           READ IXF INVALID KEY DISPLAY "NOREC".
           DISPLAY IXD.
           MOVE 2 TO RK.
           READ RLF INVALID KEY DISPLAY "R2 INVALID".
           CLOSE SQF RLF IXF.
           STOP RUN.
