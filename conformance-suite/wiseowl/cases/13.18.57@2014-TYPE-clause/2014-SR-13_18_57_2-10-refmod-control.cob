      *>--- conformance-case
      *> id: 2014-SR-13_18_57_2-10-refmod-control
      *> rules: [2014-SR-13.18.57.2-10]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.57.2 SR10: the accepted form. The program must
      *> translate and run at 2014 and print the lines of its .out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2014SR131857210AREFMODCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "D2014SR131857210AREFMODCTL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC XX VALUE "AA".
       01  WS-N PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R CONTROL IS WS-KEY(1:1) PAGE LIMIT 10 LINES
           HEADING 1 FIRST DETAIL 2.
       01  H1 TYPE CH WS-KEY(1:1) LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "H1".
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DE1".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE DE1.
           TERMINATE R.
           CLOSE PRT.
           STOP RUN.
