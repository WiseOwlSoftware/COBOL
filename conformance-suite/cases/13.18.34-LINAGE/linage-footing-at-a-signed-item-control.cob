      *>--- conformance-case
      *> id: linage-footing-at-a-signed-item-control
      *> rules: [2002-SR-13.16.32.2-1, 2014-SR-13.18.34.2-2,
      *>    SR-13.18.34.3-2]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of linage-footing-at-a-signed-item: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNFTSGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "lnftsg.prt".
       DATA DIVISION.
       FILE SECTION.
       FD  P LINAGE IS 20 LINES
               WITH FOOTING AT W-U.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-S PIC S9(2) VALUE 18.
       01  W-U PIC 9(2) VALUE 18.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
