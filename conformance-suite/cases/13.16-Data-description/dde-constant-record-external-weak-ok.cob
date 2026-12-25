      *>--- conformance-case
      *> id: dde-constant-record-external-weak-ok
      *> rules: [SR-13.16.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of dde-constant-record-external-weak:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDECRE-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C CONSTANT RECORD PIC X.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
