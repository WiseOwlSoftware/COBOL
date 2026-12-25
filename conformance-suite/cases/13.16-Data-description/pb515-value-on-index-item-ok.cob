      *>--- conformance-case
      *> id: pb515-value-on-index-item-ok
      *> rules: [2002-SR-13.14.2-10, 2014-SR-13.16.2-10, SR-13.16.3-10,
      *>    1985-SR-VI.5.14.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb515-value-on-index-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB515IDXVAL-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 I USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
