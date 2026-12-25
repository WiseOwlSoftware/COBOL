      *>--- conformance-case
      *> id: sd-without-a-record-description
      *> rules: [2002-SR-13.3.5.2-2, 2014-SR-13.4.5.2-2, SR-13.4.6.3-2,
      *>    1985-SR-XI.3.2.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: sd-without-a-record-description-ok
      *> source-format: fixed
      *>---
      *> §2023:13.4.6.3 SR2 (§2002:13.3.5.2 SR2): one or more record
      *> description entries shall be associated with a sort-merge file
      *> description entry. Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDNOREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "sdnorec.dat".
       DATA DIVISION.
       FILE SECTION.
<<     SD  F RECORD CONTAINS 10 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  W PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
