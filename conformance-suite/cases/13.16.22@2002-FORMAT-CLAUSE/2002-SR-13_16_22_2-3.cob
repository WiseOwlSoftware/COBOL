      *>--- conformance-case
      *> id: 2002-SR-13_16_22_2-3
      *> rules: [2002-SR-13.16.22.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.22.2 SR3 (FORMAT clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FMTIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "FMTIDX.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC.
          05 F1-TXT PIC X(4).
          05 F1-IDX USAGE INDEX.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY TX.
       01 N PIC 9.
       PROCEDURE DIVISION.
           SET TX TO 3
           SET F1-IDX TO TX
           MOVE "ABCD" TO F1-TXT
           OPEN OUTPUT F1
           WRITE F1-REC
           CLOSE F1
           SET TX TO 1
           OPEN INPUT F1
           READ F1 AT END DISPLAY "EOF" END-READ
           CLOSE F1
           SET TX TO F1-IDX
           SET N TO TX
           DISPLAY F1-TXT
           DISPLAY N
           STOP RUN.
