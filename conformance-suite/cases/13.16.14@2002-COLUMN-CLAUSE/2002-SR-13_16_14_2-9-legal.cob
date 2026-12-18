      *>--- conformance-case
      *> id: 2002-SR-13_16_14_2-9-legal
      *> rules: [2002-SR-13.16.14.2-9]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.14.2 SR9 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCOL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWCOL.DAT".
           SELECT IN-FILE ASSIGN TO "RWCOL.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS R1.
       FD  IN-FILE
           RECORD CONTAINS 20 CHARACTERS.
       01  IN-REC PIC X(20).
       REPORT SECTION.
       RD  R1.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN LEFT 3 PIC XX VALUE "AB".
           05 COLUMN RIGHT 10 PIC XX VALUE "XY".
           05 COLUMN 12 PIC X VALUE "Q".
           05 COLUMN CENTER 16 PIC XXX VALUE "MNO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DET
           TERMINATE R1
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END
                   DISPLAY IN-REC(3:2) " " IN-REC(9:2) " "
                       IN-REC(12:1) " " IN-REC(15:3)
           END-READ
           CLOSE IN-FILE
           STOP RUN.
