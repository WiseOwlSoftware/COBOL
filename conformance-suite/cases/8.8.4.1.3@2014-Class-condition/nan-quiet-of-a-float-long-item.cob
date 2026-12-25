      *>--- conformance-case
      *> id: nan-quiet-of-a-float-long-item
      *> rules: [2014-SR-8.8.4.1.3.2-7, SR-8.8.4.4.3-7]
      *> requires: [A.3-17, A.3-22]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: nan-quiet-of-a-float-long-item-control
      *>---
      *> §2014:8.8.4.1.3.2 SR7: with FLOAT-NOT-A-NUMBER-QUIET,
      *> "identifier-1 shall reference a data item described with a
      *> standard floating-point usage." FLOAT-LONG is none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSNANQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F1 USAGE FLOAT-LONG VALUE 1.
       01  F2 USAGE FLOAT-BINARY-64 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF F1 IS FLOAT-NOT-A-NUMBER-QUIET DISPLAY "T" END-IF
           DISPLAY "DONE"
           STOP RUN.
