      *>--- conformance-case
      *> id: level-50-in-working-storage-ok
      *> rules: [2002-SR-13.16.31.2-5, 2014-SR-13.18.33.2-5,
      *>    SR-13.18.33.3-5]
      *> accept: {from: 2002}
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
