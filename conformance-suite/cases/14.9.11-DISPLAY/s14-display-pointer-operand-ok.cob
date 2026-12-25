      *>--- conformance-case
      *> id: s14-display-pointer-operand-ok
      *> rules: [2002-SR-14.8.10.2-1, 2014-SR-14.9.10.2-1,
      *>    SR-14.9.11.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-display-pointer-operand:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DPT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY X
           STOP RUN.
