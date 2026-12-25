      *>--- conformance-case
      *> id: c13n2-value-alphabet-national-literals-ok
      *> rules: [SR-13.18.63.3-31, 2014-SR-13.18.63.2-26,
      *>    2002-SR-13.16.61.2-23]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of c13n2-value-alphabet-national-literals: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2624ED7C6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL FOR NATIONAL IS N"ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC N VALUE N"B".
          88 C VALUE N"A" THRU N"C" IN AL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
