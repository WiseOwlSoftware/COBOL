      *>--- conformance-case
      *> id: g2-dde-fd-external-filler-record-ok
      *> rules: [2002-SR-13.14.2-7, 2014-SR-13.16.2-7, SR-13.16.3-7,
      *>    1985-SR-X.4.3.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of g2-dde-fd-external-filler-record:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDE04-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g2sr7.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS EXTERNAL.
       01  F-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
