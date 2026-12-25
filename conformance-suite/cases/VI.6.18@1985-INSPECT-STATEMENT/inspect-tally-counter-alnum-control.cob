      *>--- conformance-case
      *> id: inspect-tally-counter-alnum-control
      *> rules: [2002-SR-14.8.21.2-5, 2014-SR-14.9.21.2-5,
      *>    SR-14.9.22.3-5, 1985-SR-VI.6.18.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-tally-counter-alnum:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPCTR-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "AAXAA".
       01 CT PIC X(3) VALUE "000".
       01 NC PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X TALLYING NC FOR ALL "A".
           DISPLAY "OK".
           STOP RUN.
