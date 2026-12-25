      *>--- conformance-case
      *> id: dde-value-on-pointer-item
      *> rules: [2002-SR-13.14.2-10, 2014-SR-13.16.2-10, SR-13.16.3-10]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: dde-value-on-pointer-item-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR10 (§2002:13.14.2 SR10): the VALUE clause shall
      *> not be specified for data items of class pointer.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEVPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  P USAGE POINTER VALUE 0.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
