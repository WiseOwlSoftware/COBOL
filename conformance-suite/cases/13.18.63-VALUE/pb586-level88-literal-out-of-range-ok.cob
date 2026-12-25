      *>--- conformance-case
      *> id: pb586-level88-literal-out-of-range-ok
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-SR-VI.5.15.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb586-level88-literal-out-of-range: the same
      * program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C22EC3C708.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(2).
       88 C-BIG VALUE 12.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
