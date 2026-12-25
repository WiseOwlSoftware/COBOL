      *>--- conformance-case
      *> id: r85-file-in-two-same-record-areas-control
      *> rules: [1985-SR-VII.2.13.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.13.3 SR3: "A file-name must not appear in more
      *> than one SAME RECORD AREA clause." The program without the
      *> violation; the control of r85-file-in-two-same-record-areas.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ACC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85ACC1.DAT".
           SELECT F2 ASSIGN TO "R85ACC2.DAT".
           SELECT F3 ASSIGN TO "R85ACC3.DAT".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2 F3.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  F3.
       01  F3-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
