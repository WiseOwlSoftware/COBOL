      *>--- conformance-case
      *> id: pb5924-level-numbers-not-identical-85-control
      *> rules: [1985-SR-IV.4.3.2.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-level-numbers-not-identical-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLNID-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A             PIC X VALUE "A".
           05  B             PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           STOP RUN.
