      *>--- conformance-case
      *> id: same-file-name-1-not-in-file-control-control
      *> rules: [SR-12.4.6.4.3-2, 2014-SR-12.4.6.2-2, 2002-SR-12.3.6.2-2,
      *>    1985-SR-VII.2.13.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of same-file-name-1-not-in-file-control:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SFN1NFK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "sfn1nk1.dat".
           SELECT F2 ASSIGN TO "sfn1nk2.dat".
       I-O-CONTROL.
           SAME AREA FOR F2 F1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       FD F2.
       01 F2-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM SFN1NFK.
