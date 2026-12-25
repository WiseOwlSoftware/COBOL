      *>--- conformance-case
      *> id: 1985-SR-X_1_3_8_2-p3-control
      *> rules: [1985-SR-X.1.3.8.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-X_1_3_8_2-p3: the same program with the
      *> violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XOUT-C.
       DATA DIVISION.
       PROCEDURE DIVISION.
       P-1.
           CONTINUE.
           CALL "XIN".
           DISPLAY "OK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "x16f1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1 GLOBAL.
       01 R1 PIC X(4).
       PROCEDURE DIVISION.
       I-1.
           EXIT PROGRAM.
       END PROGRAM XIN.
       END PROGRAM XOUT-C.
