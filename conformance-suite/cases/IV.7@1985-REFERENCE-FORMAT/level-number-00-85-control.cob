      *>--- conformance-case
      *> id: level-number-00-85-control
      *> rules: [1985-SR-IV.7.4-p6, 1985-SR-VI.5.3.3-1,
      *>    1985-SR-VI.5.7.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of level-number-00-85: the entry has the
      *> level-number 02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV00C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  G-1 PIC X(3) VALUE "TWO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           STOP RUN.
