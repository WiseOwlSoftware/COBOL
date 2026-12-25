      *>--- conformance-case
      *> id: screen-entry-without-level-number
      *> rules: [2002-SR-13.16.31.2-1, 2014-SR-13.18.33.2-1,
      *>    SR-13.18.33.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: screen-entry-without-level-number-control
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.31.2 SR1: "A level-number is required as the first
      *> element in each data description or screen description entry"
      *> (§2014:13.18.33.2 SR1 and §2023:13.18.33.3 SR1 likewise). The
      *> marked screen description entry begins with its name. Fails if
      *> the program is accepted with no diagnostic at the marked
      *> entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SLVLNONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(3) VALUE "ABC".
       SCREEN SECTION.
       01  SCR.
           05  SCR-F LINE 1 COLUMN 1 PIC X(3) FROM W.
<<         SCR-G LINE 2 COLUMN 1 PIC X(3) FROM W.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
