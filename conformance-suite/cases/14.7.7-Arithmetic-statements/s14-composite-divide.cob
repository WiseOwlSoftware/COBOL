      *>--- conformance-case
      *> id: s14-composite-divide
      *> rules: [2014-SR-14.7.6-2, SR-14.7.7-2,
      *>    2002-SR-14.8.11.2-4, 2014-SR-14.9.11.2-4, SR-14.9.12.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-composite-divide-ok
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> §2023:14.7.7 SR2: the composite of operands has at most 31
      *> digits; that of the receiving A and B on the marked line has 32.
      *> §2023:14.9.12.3 SR4 (§2014:14.9.11.2 SR4, §2002:14.8.11.2 SR4):
      *> it is determined "by using all of the operands in the
      *> statement". Fails if only the first receiving item is used.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CMDIVI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 6.
       01 B PIC 9V9 VALUE 2.
       01 C PIC 9(5) VALUE 2.
       01 BL USAGE BINARY-LONG VALUE 1.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
       MAIN-P.
<<         DIVIDE 2 INTO A B
           IF A = 3 AND C = 1 DISPLAY "OK" END-IF
           STOP RUN.
