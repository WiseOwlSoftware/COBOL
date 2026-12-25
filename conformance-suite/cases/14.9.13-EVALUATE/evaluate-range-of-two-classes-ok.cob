      *>--- conformance-case
      *> id: evaluate-range-of-two-classes-ok
      *> rules: [1985-SR-VI.6.13.3-4, 2002-SR-14.8.12.2-4,
      *>    2014-SR-14.9.12.2-4, SR-14.9.13.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of evaluate-range-of-two-classes:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EVRG2C-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC X VALUE "B".
       01 LO PIC X VALUE "A".
       01 HI PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE S WHEN LO THRU HI
                   DISPLAY "IN"
               WHEN OTHER
                   DISPLAY "OUT"
           END-EVALUATE
           STOP RUN.
