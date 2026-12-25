      *>--- conformance-case
      *> id: level-50-in-working-storage-ok
      *> rules: [2002-SR-13.16.31.2-5, 2014-SR-13.18.33.2-5,
      *>    SR-13.18.33.3-5, 1985-SR-VI.5.7.3-3, 2002-SR-13.14.2-1,
      *>    2014-SR-13.16.2-1, SR-13.16.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of level-50-in-working-storage:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV50WO-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
       05  X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
