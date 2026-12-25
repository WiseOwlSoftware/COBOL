      *>--- conformance-case
      *> id: contained-program-report-name-referenced-85-control
      *> rules: [1985-SR-X.1.3.8.2-p3]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of contained-program-report-name-referenced-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTRPT-C.
       PROCEDURE DIVISION.
       P-1.
           CALL "XIN".
           CONTINUE.
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "xin85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD F1 GLOBAL REPORT IS RP1.
       REPORT SECTION.
       RD RP1 GLOBAL PAGE LIMIT IS 20 LINES.
       01 D1 TYPE DETAIL LINE PLUS 1.
          02 COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       I-1.
           OPEN OUTPUT F1.
       I-2.
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM OUTRPT-C.
