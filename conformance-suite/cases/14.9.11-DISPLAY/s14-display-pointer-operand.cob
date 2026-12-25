      *>--- conformance-case
      *> id: s14-display-pointer-operand
      *> rules: [2002-SR-14.8.10.2-1, 2014-SR-14.9.10.2-1,
      *>    SR-14.9.11.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-display-pointer-operand-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.11.3 SR1: identifier-1 of DISPLAY is not a data
      *> item of class object or pointer. P is a data item of class pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DPT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
<<         DISPLAY P
           STOP RUN.
