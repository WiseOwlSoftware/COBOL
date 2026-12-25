      *>--- conformance-case
      *> id: s14-composite-beside-binary
      *> rules: [2014-SR-14.7.6-2, SR-14.7.7-2, 2002-SR-14.6.6-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-composite-beside-binary-ok
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:14.7.7 SR2: the composite of operands has at most 31
      *> digits; with a binary operand, that of the others, A and B, has 32.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CMBESI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 6.
       01 B PIC 9V9 VALUE 2.
       01 C PIC 9(5) VALUE 2.
       01 BL USAGE BINARY-LONG VALUE 1.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
       MAIN-P.
<<         ADD BL A B GIVING R
           IF R = 9 DISPLAY "OK" END-IF
           STOP RUN.
