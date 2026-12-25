      *>--- conformance-case
      *> id: constant-byte-length-dynamic-item
      *> rules: [2014-SR-13.10.2-12, SR-13.10.3-12]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: constant-byte-length-dynamic-item-ok
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR12: data-name-1 (BYTE-LENGTH OF) shall not be a
      *> dynamic-length elementary item.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONBLDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X DYNAMIC LENGTH.
<<     01  K CONSTANT AS BYTE-LENGTH OF W.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
