      *>--- conformance-case
      *> id: 2002-GR-13_16_14_3-11
      *> rules: [2002-GR-13.16.14.3-11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.14.3 GR11 (COLUMN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. UNDECIDED:
      *> the confirmation pass asked whether the text decides the
      *> outcome: Does 2002 define the stored form of report lines
      *> written with vertical positioning, so that re-reading the file
      *> as RECORD CONTAINS 10 sequential records gives exactly three
      *> 10-character records? Placed from the audit's draft, its
      *> confirmation UNDECIDED by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWBLANK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RWBLANK.TXT".
           SELECT IN-FILE ASSIGN TO "RWBLANK.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 10 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 10 CHARACTERS.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(3) VALUE "AAA".
           05 LINE PLUS 1.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
              READ IN-FILE
                 AT END MOVE "Y" TO WS-EOF
                 NOT AT END DISPLAY "<" IN-REC ">"
              END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
