      *>--- conformance-case
      *> id: record-that-starts-at-level-05-85-control
      *> rules: [1985-SR-IV.4.3.2.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of record-that-starts-at-level-05-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVL05-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY A.
           STOP RUN.
