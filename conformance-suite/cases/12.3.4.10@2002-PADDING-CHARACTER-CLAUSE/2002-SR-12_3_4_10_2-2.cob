      *>--- conformance-case
      *> id: 2002-SR-12_3_4_10_2-2
      *> rules: [2002-SR-12.3.4.10.2-2]
      *> accept: [2002]
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.2 SR2 (PADDING CHARACTER clause). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PADQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "PADQUAL.DAT"
               ORGANIZATION IS SEQUENTIAL
               PADDING CHARACTER IS PAD-CHAR OF PAD-GROUP-A.
       DATA DIVISION.
       FILE SECTION.
       FD  PFILE.
       01  PREC            PIC X(5).
       WORKING-STORAGE SECTION.
       01  PAD-GROUP-A.
           05  PAD-CHAR    PIC X VALUE "*".
       01  PAD-GROUP-B.
           05  PAD-CHAR    PIC X VALUE "#".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PFILE
           MOVE "HELLO" TO PREC
           WRITE PREC
           CLOSE PFILE
           OPEN INPUT PFILE
           READ PFILE
               AT END DISPLAY "EOF"
           END-READ
           DISPLAY PREC
           CLOSE PFILE
           DISPLAY PAD-CHAR OF PAD-GROUP-A
           STOP RUN.
