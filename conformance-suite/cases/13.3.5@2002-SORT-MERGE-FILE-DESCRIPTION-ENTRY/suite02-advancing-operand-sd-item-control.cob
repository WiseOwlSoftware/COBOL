      *>--- conformance-case
      *> id: suite02-advancing-operand-sd-item-control
      *> rules: [2002-SR-13.3.5.2-4, 2014-SR-13.4.5.2-4,
      *>    SR-13.4.6.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> The control of suite02-advancing-operand-sd-item-flagged: the
      *> program with the ADVANCING operand a working-storage item. It
      *> displays MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW3ADC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "TW3ADV.TMP".
           SELECT OF1 ASSIGN TO "TW3ADV.TXT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SW-REC.
           05  SW-N PIC 9.
           05  SW-K PIC X(3).
       FD  OF1.
       01  OF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "MAIN".
           STOP RUN.
       P1.
           WRITE OF-REC AFTER ADVANCING WS-N LINES.
