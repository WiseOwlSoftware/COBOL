      *>--- conformance-case
      *> id: 2002-SR-13_16_39_2-1
      *> rules: [2002-SR-13.16.39.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.39.2 SR1 (PRESENT WHEN clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PWRPT.TXT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT IN-FILE ASSIGN TO "PWRPT.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 7 CHARACTERS
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 7 CHARACTERS.
       01  IN-REC            PIC X(7).
       WORKING-STORAGE SECTION.
       01  SW                PIC 9 VALUE 0.
       01  EOF-SW            PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05 COLUMN 1 PIC X(3) VALUE "ONE"
              PRESENT WHEN SW = 1.
           05 COLUMN 4 PIC X(3) VALUE "TWO"
              PRESENT WHEN SW = 2.
           05 COLUMN 7 PIC X VALUE "|".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           MOVE 1 TO SW
           GENERATE DL
           MOVE 2 TO SW
           GENERATE DL
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL EOF-SW = 1
               READ IN-FILE
                   AT END
                       MOVE 1 TO EOF-SW
                   NOT AT END
                       DISPLAY IN-REC
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
