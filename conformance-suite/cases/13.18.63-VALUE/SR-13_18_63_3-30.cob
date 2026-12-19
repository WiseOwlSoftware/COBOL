      *>--- conformance-case
      *> id: SR-13_18_63_3-30
      *> rules: [SR-13.18.63.3-30]
      *> accept: {from: 2023}
      *> requires: [A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.3 SR30 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALRPT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "VALRPT.TXT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "VALRPT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 20 CHARACTERS
           REPORT IS R1.
       FD  IN-FILE
           RECORD CONTAINS 20 CHARACTERS.
       01  IN-REC PIC X(20).
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC X VALUE "N".
           88 WS-EOF VALUE "Y".
       REPORT SECTION.
       RD  R1.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC X(5) VALUE "HELLO".
           05 COLUMN 7 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE R1
           GENERATE DETAIL-LINE
           TERMINATE R1
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           READ IN-FILE
               AT END SET WS-EOF TO TRUE
                      MOVE SPACES TO IN-REC
           END-READ
           CLOSE IN-FILE
           DISPLAY IN-REC(1:11)
           IF WS-EOF
               DISPLAY "EOF"
           ELSE
               DISPLAY "READ OK"
           END-IF
           STOP RUN.
