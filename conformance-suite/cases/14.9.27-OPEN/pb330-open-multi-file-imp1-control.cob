      *>--- conformance-case
      *> id: pb330-open-multi-file-imp1-control
      *> rules: [SR-14.9.27.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> pb330-open-multi-file-imp1:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB330NEG-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb330n1.txt".
           SELECT F2 ASSIGN TO "pb330n2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X(5).
       FD F2.
       01 R-F2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               OPEN OUTPUT F1
           WHEN EXCEPTION F1
               CONTINUE
           END-PERFORM.
           DISPLAY "OK"
           STOP RUN.
