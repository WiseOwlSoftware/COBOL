      *>--- conformance-case
      *> id: r85-file-in-two-same-record-areas
      *> rules: [1985-SR-VII.2.13.3-3, 1985-SR-XI.2.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-file-in-two-same-record-areas-control
      *> source-format: fixed
      *>---
      *> §1985:VII.2.13.3 SR3: "A file-name must not appear in more
      *> than one SAME RECORD AREA clause." F2 appears in two SAME
      *> RECORD AREA clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ACF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85ACF1.DAT".
           SELECT F2 ASSIGN TO "R85ACF2.DAT".
           SELECT F3 ASSIGN TO "R85ACF3.DAT".
       I-O-CONTROL.
<<         SAME RECORD AREA FOR F1 F2 SAME RECORD AREA FOR F2 F3.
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
