      *>--- conformance-case
      *> id: 2014-SR-13_18_39_2-6-legal
      *> rules: [2014-SR-13.18.39.2-6, SR-13.18.39.3-6,
      *>    2002-SR-13.16.37.2-6]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.39.2 SR6 (PAGE clause). "Wherever
      *> specified, they shall be in ascending order, with equality
      *> allowed." HEADING, FIRST DETAIL, LAST CONTROL HEADING, LAST
      *> DETAIL, FOOTING and the page limit are all 4: the detail is
      *> printed on line 4 of page 1, and the page has no other line.
      *> Fails if one of the integers has to be less than the next.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RF3540.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "RF3540.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  CK PIC X VALUE "A".
       01  LC PIC Z9.
       01  PC PIC Z9.
       REPORT SECTION.
       RD  RP PAGE LIMIT 4 HEADING 4 FIRST DETAIL 4
           LAST CH 4 LAST DETAIL 4 FOOTING 4.
       01  DL TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPF.
           INITIATE RP.
           GENERATE DL.
           MOVE LINE-COUNTER TO LC.
           MOVE PAGE-COUNTER TO PC.
           DISPLAY "DE " PC "/" LC.
           TERMINATE RP.
           MOVE LINE-COUNTER TO LC.
           MOVE PAGE-COUNTER TO PC.
           DISPLAY "END " PC "/" LC.
           CLOSE RPF.
           STOP RUN.
