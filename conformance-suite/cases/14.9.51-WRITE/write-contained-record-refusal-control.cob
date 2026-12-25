      *>--- conformance-case
      *> id: write-contained-record-refusal-control
      *> rules: [SR-14.9.51.3-21, 2014-SR-14.9.47.2-20]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The legal twin of a contained WRITE of a record whose file is
      *> not global: here the file description entry contains a GLOBAL
      *> clause (ISO 14.9.51.3 SR21).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WGOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4WGOKF1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS GLOBAL.
       01 R1 PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT F1.
           CALL "C4WGOKI".
           CLOSE F1.
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4WGOKI.
       PROCEDURE DIVISION.
       M.
           MOVE "INNER" TO R1.
           WRITE R1.
           EXIT PROGRAM.
       END PROGRAM C4WGOKI.
       END PROGRAM C4WGOK.
