      *>--- conformance-case
      *> id: numeric-literal-with-an-exponent-85-control
      *> rules: [1985-SR-IV.4.2.2.2.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of numeric-literal-with-an-exponent-85: the same
      *> program without the violation. The value is written with
      *> digits alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC 9(5) VALUE ZERO.
       01  ED PIC Z(4)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1500 TO X.
           MOVE X TO ED.
           DISPLAY "[" ED "]".
           STOP RUN.
