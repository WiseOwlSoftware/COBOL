      *>--- conformance-case
      *> id: inspect-tally-counter-alnum
      *> rules: [2002-SR-14.8.21.2-5, 2014-SR-14.9.21.2-5,
      *>    SR-14.9.22.3-5, 1985-SR-VI.6.18.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: inspect-tally-counter-alnum-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPCTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 CT PIC X(3) VALUE "000".
       01 NC PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT X TALLYING CT FOR ALL "A".
           DISPLAY "OK".
           STOP RUN.
