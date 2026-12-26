      *>--- conformance-case
      *> id: level-00-under-an-fd
      *> rules: [2002-SR-13.16.31.2-2, 2014-SR-13.18.33.2-2,
      *>    SR-13.18.33.3-2, 1985-SR-VI.5.7.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: level-00-under-an-fd-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.31.2 SR2: "Data description entries subordinate to
      *> a CD, FD, or SD entry shall have level-numbers with the values
      *> 66, 88, or 1 through 49." (§1985:VI.5.7.3 SR2 says the same,
      *> §2014:13.18.33.2 SR2 and §2023:13.18.33.3 SR2 without the CD
      *> entry.)
      *> An entry below the record of an FD entry has level 00, the
      *> number before the range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVFD00.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "lvfd00.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
<<         00  R-FLD PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
