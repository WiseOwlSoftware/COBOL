      *>--- conformance-case
      *> id: s14-composite-multiply
      *> rules: [2014-SR-14.7.6-2, SR-14.7.7-2, 2014-SR-14.9.25.2-4,
      *>    SR-14.9.26.3-4]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: s14-composite-multiply-ok
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:14.7.7 SR2: the composite of operands has at most 31
      *> digits; that of the receiving A and B on the marked line has 32.
      *> A alone has 31 of them, so a compiler that counts only the
      *> first item after BY accepts the line (§2023:14.9.26.3 SR4:
      *> "using all of the operands").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CMMULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 6.
       01 B PIC 9V9 VALUE 2.
       01 C PIC 9(5) VALUE 2.
       01 BL USAGE BINARY-LONG VALUE 1.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MULTIPLY 2 BY A B
           IF A = 12 AND C = 4 DISPLAY "OK" END-IF
           STOP RUN.
