      *>--- conformance-case
      *> id: s14-composite-divide-ok
      *> rules: [2014-SR-14.7.6-2, SR-14.7.7-2,
      *>    2002-SR-14.8.11.2-4, 2014-SR-14.9.11.2-4, SR-14.9.12.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-16]
      *> source-format: fixed
      *>---
      *> The control of s14-composite-divide:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CMDIVI-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 6.
       01 B PIC 9V9 VALUE 2.
       01 C PIC 9(5) VALUE 2.
       01 BL USAGE BINARY-LONG VALUE 1.
       01 R PIC 9(31).
       PROCEDURE DIVISION.
       MAIN-P.
           DIVIDE 2 INTO A C
           IF A = 3 AND C = 1 DISPLAY "OK" END-IF
           STOP RUN.
