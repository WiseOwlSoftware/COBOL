      *>--- conformance-case
      *> id: 1985-SR-VII_2_12_3-2
      *> rules: [1985-SR-VII.2.12.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VII_2_12_3-2-control
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.12.3 SR2: "The END OF REEL/UNIT phrase may only be
      *> used if file-name-2 is a sequentially organized file." The
      *> file of the REEL phrase is relative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85A6F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85A6F1.DAT".
           SELECT CKPT ASSIGN TO "R85A6F2.DAT".
           SELECT RELF ASSIGN TO "R85A6F3.DAT"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
<<         RERUN ON CKPT EVERY END OF REEL OF RELF.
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
