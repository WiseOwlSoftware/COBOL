      *>--- conformance-case
      *> id: invalid-on-an-object-reference
      *> rules: [2002-SR-13.16.29.2-1, 2014-SR-13.18.31.2-1,
      *>    SR-13.18.31.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invalid-on-an-object-reference-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.31.3 SR1: the subject of an INVALID clause shall not be of
      *> class object.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z PIC X VALUE "N".
<<     01  X USAGE OBJECT REFERENCE INVALID WHEN Z = "Q".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
