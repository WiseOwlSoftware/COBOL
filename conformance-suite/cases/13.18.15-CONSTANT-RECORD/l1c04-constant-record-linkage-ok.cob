      *>--- conformance-case
      *> id: l1c04-constant-record-linkage-ok
      *> rules: [SR-13.18.15.3-1, 2014-SR-13.18.15.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of l1c04-constant-record-linkage: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2C1D2916E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X VALUE "A".
       01 LK-CFG CONSTANT RECORD.
          05 LK-TAG PIC X(4) VALUE "COBL".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY W-X.
           GOBACK.
