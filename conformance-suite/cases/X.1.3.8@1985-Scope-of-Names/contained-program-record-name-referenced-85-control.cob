      *>--- conformance-case
      *> id: contained-program-record-name-referenced-85-control
      *> rules: [1985-SR-X.1.3.8.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of contained-program-record-name-referenced-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTREC-C.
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
       FD F1 GLOBAL.
       01 R1 PIC X(4).
       PROCEDURE DIVISION.
       I-1.
           OPEN OUTPUT F1.
       I-2.
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM OUTREC-C.
