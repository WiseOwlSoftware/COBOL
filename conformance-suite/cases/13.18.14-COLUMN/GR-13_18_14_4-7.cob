      *>--- conformance-case
      *> id: GR-13_18_14_4-7
      *> rules: [GR-13.18.14.4-7, 2014-GR-13.18.14.3-7,
      *>    2014-GR-13.18.14.3-8]
      *> accept: {from: 2014}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.14.4 GR7 (COLUMN clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:13.18.14.4 GR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HCOUNT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "HCOUNT.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "HCOUNT.DAT"
               ORGANIZATION IS SEQUENTIAL.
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
       01  DL TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN PLUS 2 PIC X(3) VALUE "ABC".
               10  COLUMN PLUS 2 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DL
           TERMINATE R1
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END
                   DISPLAY "[" IN-REC(1:7) "]"
           END-READ
           CLOSE IN-FILE
           STOP RUN.
