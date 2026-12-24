      *>--- conformance-case
      *> id: l1c04-constant-record-file-section-ok
      *> rules: [SR-13.18.15.3-1, 2014-SR-13.18.15.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of l1c04-constant-record-file-section: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2F528B023.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "L1C04B.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-OUT PIC X(4).
       WORKING-STORAGE SECTION.
       01 F1-REC CONSTANT RECORD.
          05 F1-TAG PIC X(4) VALUE "COBL".
       01 W-X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY W-X.
           STOP RUN.
