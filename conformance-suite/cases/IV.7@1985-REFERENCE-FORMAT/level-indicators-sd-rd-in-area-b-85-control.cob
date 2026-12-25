      *>--- conformance-case
      *> id: level-indicators-sd-rd-in-area-b-85-control
      *> rules: [1985-SR-IV.7.4-p4]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of level-indicator-sd-in-area-b-85 and of
      *> level-indicator-rd-in-area-b-85: SD and RD begin in area A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLINDC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "LVLIND.TMP".
           SELECT SF ASSIGN TO "LVLINDW.TMP".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       SD  SF.
       01  SF-R PIC X.
       REPORT SECTION.
       RD  RP.
       01  DETL TYPE DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC XX VALUE "OK".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
