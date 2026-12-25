      *>--- conformance-case
      *> id: g2-dde-ws-sync-group-ok
      *> rules: [2002-SR-13.14.2-11, 2014-SR-13.16.2-11,
      *>    1985-GR-VI.5.3.4-1]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of g2-dde-ws-sync-group:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP08-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WREC.
           05 G1.
              10 B1 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
