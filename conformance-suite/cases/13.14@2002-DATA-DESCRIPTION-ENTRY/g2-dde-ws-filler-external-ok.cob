      *>--- conformance-case
      *> id: g2-dde-ws-filler-external-ok
      *> rules: [2002-SR-13.14.2-7, 2014-SR-13.16.2-7, SR-13.16.3-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of g2-dde-ws-filler-external:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE06-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X-NAME PIC X IS EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
