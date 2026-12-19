      *>--- conformance-case
      *> id: SR-13_18_14_3-4
      *> rules: [SR-13.18.14.3-4]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.14.3 SR4 (COLUMN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.14.3 SR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLSARE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REPORT-FILE ASSIGN TO "RWOUT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REPORT-FILE
           RECORD CONTAINS 12 CHARACTERS
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DETAIL-LINE TYPE IS DETAIL LINE PLUS 1.
           05  COLS ARE 3 PIC X(2) VALUE "AB".
           05  COLUMN NUMBERS ARE 8 PIC X(2) VALUE "CD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REPORT-FILE
           INITIATE RPT
           GENERATE DETAIL-LINE
           TERMINATE RPT
           CLOSE REPORT-FILE
           DISPLAY "COLS ARE ACCEPTED"
           STOP RUN.
