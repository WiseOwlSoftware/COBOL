      *>--- conformance-case
      *> id: pb512-justified-on-a-group-ok
      *> rules: [2002-SR-13.14.2-11, 2014-SR-13.16.2-11, SR-13.16.3-11,
      *>    SR-13.18.32.3-1, 2014-SR-13.18.32.2-1,
      *>    2002-SR-13.16.30.2-1, 1985-GR-VI.5.3.4-1,
      *>    1985-SR-VI.5.6.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of pb512-justified-on-a-group:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB512JOG-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ab" TO G
           DISPLAY "G=[" G "]"
           STOP RUN.
