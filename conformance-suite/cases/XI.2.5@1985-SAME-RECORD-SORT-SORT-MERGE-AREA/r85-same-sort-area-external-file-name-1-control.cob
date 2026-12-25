      *>--- conformance-case
      *> id: r85-same-sort-area-external-file-name-1-control
      *> rules: [1985-SR-XI.2.5.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.3 SR2: "File-name-1 and file-name-2 may not
      *> reference an external file connector." The program without the
      *> violation; the control of
      *> r85-same-sort-area-external-file-name-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85D4C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85D4C1.DAT".
           SELECT F2 ASSIGN TO "R85D4C2.DAT".
           SELECT F3 ASSIGN TO "R85D4C3.DAT".
       I-O-CONTROL.
           SAME SORT AREA FOR F3 F2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 IS EXTERNAL.
       01  F1-REC PIC X(5).
       SD  F2.
       01  F2-REC PIC X(5).
       FD  F3.
       01  F3-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
