      *>--- conformance-case
      *> id: subtract-a-group-item-control
      *> rules: [1985-SR-VI.6.26.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of subtract-a-group-item: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBGRPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  G1 PIC 99 VALUE 12.
       01  N PIC 99 VALUE 50.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SUBTRACT G1 FROM N.
           MOVE N TO N-E.
           DISPLAY N-E.
           STOP RUN.
