      *>--- conformance-case
      *> id: pb485-level-50-linkage-ok
      *> rules: [2002-SR-13.16.31.2-5, 2014-SR-13.18.33.2-5,
      *>    SR-13.18.33.3-5, SR-8.5.1.3.2-p1, 2014-SR-8.5.1.2.1-p1,
      *>    1985-SR-VI.5.7.3-3, 2002-SR-8.5.1.2.1-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb485-level-50-linkage:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N2-C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  G.
           05  X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
