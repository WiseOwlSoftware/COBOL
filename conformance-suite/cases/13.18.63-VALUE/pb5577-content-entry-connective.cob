      *>--- conformance-case
      *> id: pb5577-content-entry-connective
      *> rules: [SR-13.18.63.3-39, 2014-SR-13.18.63.2-32,
      *>    2002-SR-13.16.61.2-29]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5577-content-entry-connective-control
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR39: "If the word VALUE is specified, the
      *> word IS may be specified. If the word VALUES is specified, the
      *> word ARE may be specified" (§2014:13.18.63.2 SR32 and
      *> §2002:13.16.61.2 SR29 likewise). The format of the content
      *> validation entry prints IS and ARE beside either word, so the
      *> rule says which of them goes with VALUE: here ARE does not.
      *> Fails if the program is accepted with no diagnostic at the
      *> marked entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 QTY-REC.
          05 QTY PIC 99.
<<           88 VALUE 1 THRU 50 ARE VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
