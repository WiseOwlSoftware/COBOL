      *>--- conformance-case
      *> id: 1985-SR-VII_2_12_3-1-control
      *> rules: [1985-SR-VII.2.12.3-1]
      *> accept: [85]
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.12.3 SR1: "File-name-1 must be a sequentially
      *> organized file." The program without the violation; the
      *> control of 1985-SR-VII_2_12_3-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85A5C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85A5C1.DAT".
           SELECT CKPT ASSIGN TO "R85A5C2.DAT".
           SELECT RELF ASSIGN TO "R85A5C3.DAT"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
<<         RERUN ON CKPT EVERY END OF REEL OF F1.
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
