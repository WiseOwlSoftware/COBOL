      *>--- conformance-case
      *> id: scr-sr-column-plus-on-the-first-item-of-the-second-record
      *> rules: [2002-SR-13.16.14.2-13, 2014-SR-13.18.14.2-13,
      *>    SR-13.18.14.3-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: scr-sr-first-item-of-the-second-record-control
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.14.2 SR13 (§2014:13.18.14.2 SR13, §2023:13.18.14.3
      *> SR13): "Neither the PLUS phrase nor the MINUS phrase shall be
      *> specified for the first elementary item in a screen record."
      *> S2 is the second record of the screen section, and the COLUMN
      *> clause of its first elementary item has the PLUS phrase. A
      *> compiler that looks for one first item in the whole section
      *> accepts it and fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRX2RC.
       DATA DIVISION.
       SCREEN SECTION.
       01  S1.
           05  LINE 1 COLUMN 1 VALUE "A".
       01  S2.
<<         05  LINE 2 COLUMN PLUS 1 VALUE "B".
           05  LINE 3 COLUMN 1 VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ACCEPTED"
           STOP RUN.
