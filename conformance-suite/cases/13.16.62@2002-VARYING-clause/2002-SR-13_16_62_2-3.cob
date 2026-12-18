      *>--- conformance-case
      *> id: 2002-SR-13_16_62_2-3
      *> rules: [2002-SR-13.16.62.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.62.2 SR3 (VARYING clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARYTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VARYRPT".
           SELECT IN-FILE ASSIGN TO "VARYRPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 80 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 80 CHARACTERS.
       01  IN-REC PIC X(80).
       REPORT SECTION.
       RD  RPT.
       01  DET-LINE TYPE DETAIL LINE PLUS 1.
           05  OCCURS 3 TIMES VARYING R-I FROM 1 BY R-I.
               10  COLUMN PLUS 2 PIC 9 SOURCE R-I.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET-LINE
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END DISPLAY "NO DATA"
               NOT AT END DISPLAY FUNCTION TRIM(IN-REC)
           END-READ
           CLOSE IN-FILE
           STOP RUN.
