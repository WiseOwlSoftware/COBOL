      *>--- conformance-case
      *> id: numeric-literal-with-an-exponent-85
      *> rules: [1985-SR-IV.4.2.2.2.2-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: numeric-literal-with-an-exponent-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.2.2 p1: "A numeric literal is a
      *> character-string whose characters are selected from the digits
      *> '0' through '9', the plus sign, the minus sign, and the
      *> decimal point." The literal of the marked line has the letter
      *> E: it is the floating-point literal of COBOL 2002.
      *> Fails if that form is accepted at 85 too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LITEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X  PIC 9(5) VALUE ZERO.
       01  ED PIC Z(4)9.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE 1.5E+3 TO X.
           MOVE X TO ED.
           DISPLAY "[" ED "]".
           STOP RUN.
