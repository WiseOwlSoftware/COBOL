      *>--- conformance-case
      *> id: multiply-alphanumeric-literal-by-giving
      *> rules: [2002-SR-14.8.25.2-3, 2014-SR-14.9.25.2-3,
      *>    SR-14.9.26.3-3, 1985-SR-VI.6.20.3-2]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: multiply-by-alphanumeric-literal-giving-control
      *>---
      *> The leg of §2002:14.8.25.2 SR3, §2014:14.9.25.2 SR3,
      *> §2023:14.9.26.3 SR3, §1985:VI.6.20.3 SR2: literal-1 is an
      *> alphanumeric literal, in format 2. Fails if literal-1 is
      *> checked in format 1 only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "3".
       01 M PIC 9 VALUE 3.
       01 N PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MULTIPLY "2" BY 3 GIVING N.
           DISPLAY "DONE".
           STOP RUN.
