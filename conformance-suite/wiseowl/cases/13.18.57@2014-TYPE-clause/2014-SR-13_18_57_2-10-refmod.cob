      *>--- conformance-case
      *> id: 2014-SR-13_18_57_2-10-refmod
      *> rules: [2014-SR-13.18.57.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.57.2 SR10: a reference modifier of a TYPE operand that is not an
      *> integer literal is refused. The operand then differs from every
      *> CONTROL operand too; that second diagnostic is inherent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2014SR131857210AREFMOD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "D2014SR131857210AREFMOD.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC XX VALUE "AA".
       01  WS-N PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R CONTROL IS WS-KEY(1:1) PAGE LIMIT 10 LINES
           HEADING 1 FIRST DETAIL 2.
       01  H1 TYPE CH WS-KEY(WS-N:1) LINE PLUS 1.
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
