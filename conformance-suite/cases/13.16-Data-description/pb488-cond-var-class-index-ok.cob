      *>--- conformance-case
      *> id: pb488-cond-var-class-index-ok
      *> rules: [2002-SR-13.14.2-22, 2014-SR-13.16.2-24, SR-13.16.3-24,
      *>    SR-13.18.60.3-11, 2014-SR-13.18.60.2-11,
      *>    1985-GR-VI.5.3.4-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb488-cond-var-class-index:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB488-COND-VAR-CLASS-INDEX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
