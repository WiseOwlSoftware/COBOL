      *>--- conformance-case
      *> id: 2014-SR-13_18_33_2-2-2
      *> rules: [2014-SR-13.18.33.2-2, 2002-SR-13.16.31.2-2,
      *>    SR-13.18.33.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_33_2-2-2-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.31.2 SR2: "Data description entries subordinate to
      *> a CD, FD, or SD entry shall have level-numbers with the values
      *> 66, 88, or 1 through 49." (§2014:13.18.33.2 SR2 and
      *> §2023:13.18.33.3 SR2 without the CD entry.)
      *> An entry below the record of an SD entry has level 50, the
      *> first number after the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L2SD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "l2sd.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  S-REC.
<<         50  S-FLD PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
