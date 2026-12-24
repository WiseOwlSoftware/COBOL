      *>--- conformance-case
      *> id: 2002-GR-13_13_3-2-2
      *> rules: [2002-GR-13.13.3-2, 2014-GR-13.15.3-2,
      *>    2014-SR-13.18.60.2-7]
      *> accept: [2002, 2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.13.3 GR2: USAGE, PICTURE, BLANK WHEN ZERO and
      *> JUSTIFIED on a report item obey the general rules of the same
      *> clauses of a data description entry. The report file is read
      *> back and each line DISPLAYed between brackets.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGBACK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RGBACK.TXT".
           SELECT IN-FILE ASSIGN TO "RGBACK.TXT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE.
       01  IN-CH           PIC X.
       WORKING-STORAGE SECTION.
       01  WS-NUM          PIC 9(4) VALUE 0.
       01  WS-TXT          PIC X(2) VALUE "AB".
       01  WS-AMT          PIC 9(3)V99 VALUE 12.50.
       01  WS-EOF          PIC X VALUE "N".
       01  WS-LINE         PIC X(20) VALUE SPACES.
       01  WS-POS          PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT.
       01  DET TYPE DETAIL LINE PLUS 1.
           05 COLUMN 1  PIC 9(4) USAGE DISPLAY SOURCE WS-NUM
                 BLANK WHEN ZERO.
           05 COLUMN 6  PIC X(5) JUSTIFIED RIGHT SOURCE WS-TXT.
           05 COLUMN 12 PIC ZZ9.99 SOURCE WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE
           INITIATE RPT
           GENERATE DET
           MOVE 7 TO WS-NUM
           GENERATE DET
           TERMINATE RPT
           CLOSE RPT-FILE
           OPEN INPUT IN-FILE
           PERFORM UNTIL WS-EOF = "Y"
               READ IN-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-CH
               END-READ
           END-PERFORM
           CLOSE IN-FILE
           STOP RUN.
       TAKE-CH.
           EVALUATE IN-CH
               WHEN X"0A"
                   IF WS-LINE NOT = SPACES
                       DISPLAY "[" WS-LINE "]"
                   END-IF
                   MOVE SPACES TO WS-LINE
                   MOVE 0 TO WS-POS
               WHEN X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-POS
                   MOVE IN-CH TO WS-LINE (WS-POS:1)
           END-EVALUATE.
