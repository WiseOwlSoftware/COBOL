      *>--- conformance-case
      *> id: 2002-SR-13_16_31_2-1
      *> rules: [2002-SR-13.16.31.2-1, 2014-SR-13.18.33.2-1,
      *>    SR-13.18.33.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-13_16_31_2-1-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.31.2 SR1: "A level-number is required as the first
      *> element in each data description or screen description entry"
      *> (§2014:13.18.33.2 SR1 and §2023:13.18.33.3 SR1 likewise). The
      *> marked data description entry begins with its name. Fails if
      *> the program is accepted with no diagnostic at the marked
      *> entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLNONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X VALUE "A".
<<     WS-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
