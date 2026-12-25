      *>--- conformance-case
      *> id: same-area-global-file-of-the-container
      *> rules: [SR-12.4.6.4.3-2, 2014-SR-12.4.6.2-2,
      *>    2002-SR-12.3.6.2-2, 1985-SR-VII.2.13.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: same-area-global-file-of-the-container-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR2: "File-name-1 and file-name-2 shall be
      *> specified in the FILE-CONTROL paragraph of the source element
      *> that contains this SAME clause." §1985:VII.2.13.3 SR1: "of the
      *> same program". GF is a global file-name of the containing
      *> program, not of this FILE-CONTROL paragraph. Fails if the
      *> clause takes any file-name that is known in the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16SGF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "A16SGFG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  GF IS GLOBAL.
       01  GF-REC PIC X(6).
       PROCEDURE DIVISION.
       P1.
           CALL "A16SGFI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16SGFI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A16SGFI1.DAT".
           SELECT F2 ASSIGN TO "A16SGFI2.DAT".
       I-O-CONTROL.
<<         SAME AREA FOR F1 GF.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(6).
       FD  F2.
       01  F2-REC PIC X(6).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM A16SGFI.
       END PROGRAM A16SGF.
