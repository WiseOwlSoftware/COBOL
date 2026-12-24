      *>--- conformance-case
      *> id: 2002-SR-13_16_14_2-2
      *> rules: [2002-SR-13.16.14.2-2, 2014-SR-13.18.14.2-2]
      *> accept: [2002, 2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.2 SR2 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLPLUS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "COLPLUS.DAT".
           SELECT IN-FILE ASSIGN TO "COLPLUS.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 10 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 10 CHARACTERS.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X VALUE "A".
           05 COLUMN PLUS 2 PIC X VALUE "B".
           05 COLUMN + 2 PIC X VALUE "C".
       PROCEDURE DIVISION.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
           DISPLAY IN-REC(1:5)
           CLOSE IN-FILE
           STOP RUN.
