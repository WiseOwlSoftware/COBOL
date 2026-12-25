      *>--- conformance-case
      *> id: r85-relative-file-in-two-entries-control
      *> rules: [1985-SR-VIII.2.3.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.3 SR2: "Each file-name in the Data Division
      *> must be specified only once in the FILE-CONTROL paragraph."
      *> The program without the violation; the control of
      *> r85-relative-file-in-two-entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85B1C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85B1C1.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
