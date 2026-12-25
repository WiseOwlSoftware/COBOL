      *>--- conformance-case
      *> id: concatenation-of-an-all-literal
      *> rules: [2002-SR-8.8.3.2-1, 2014-SR-8.8.3.2-1, SR-8.8.3.2-1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: concatenation-of-an-all-literal-control
      *>---
      *> §2023:8.8.3.2 SR1: "Neither literal-1 nor literal-2 shall be a
      *> figurative constant that begins with the word ALL." Another
      *> figurative constant may be an operand, as in the control.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 W PIC X(4) VALUE "AB" & ALL "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY W.
           DISPLAY "OK".
           STOP RUN.
