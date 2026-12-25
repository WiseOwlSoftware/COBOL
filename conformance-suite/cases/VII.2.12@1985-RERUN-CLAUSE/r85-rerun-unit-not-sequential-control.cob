      *>--- conformance-case
      *> id: r85-rerun-unit-not-sequential-control
      *> rules: [1985-SR-VII.2.12.3-2]
      *> accept: [85]
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.12.3 SR2: "The END OF REEL/UNIT phrase may only be
      *> used if file-name-2 is a sequentially organized file." The
      *> program without the violation; the control of
      *> r85-rerun-unit-not-sequential.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85D1C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85D1C1.DAT".
           SELECT CKPT ASSIGN TO "R85D1C2.DAT".
           SELECT RELF ASSIGN TO "R85D1C3.DAT"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
<<         RERUN ON CKPT EVERY END OF UNIT OF F1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  CKPT.
       01  CKPT-REC PIC X(80).
       FD  RELF.
       01  REL-REC PIC X(80).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
