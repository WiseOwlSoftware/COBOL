      *>--- conformance-case
      *> id: multiply-by-alphanumeric-item-giving
      *> rules: [2002-SR-14.8.25.2-1, 2014-SR-14.9.25.2-1,
      *>    SR-14.9.26.3-1, 1985-SR-VI.6.20.3-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: multiply-by-alphanumeric-item-giving-control
      *>---
      *> The leg of §2002:14.8.25.2 SR1, §2014:14.9.25.2 SR1,
      *> §2023:14.9.26.3 SR1, §1985:VI.6.20.3 SR1: identifier-2 is
      *> alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "3".
       01 M PIC 9 VALUE 3.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MULTIPLY 2 BY X GIVING N.
           DISPLAY "DONE".
           STOP RUN.
