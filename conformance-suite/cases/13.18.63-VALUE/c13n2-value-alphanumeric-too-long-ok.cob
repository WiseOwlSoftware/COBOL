      *>--- conformance-case
      *> id: c13n2-value-alphanumeric-too-long-ok
      *> rules: [1985-SR-VI.5.15.3-3, SR-13.18.63.3-4,
      *>    2014-SR-13.18.63.2-4, 2002-SR-13.16.61.2-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-alphanumeric-too-long: the same program
      *> without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2E1FA66DC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
