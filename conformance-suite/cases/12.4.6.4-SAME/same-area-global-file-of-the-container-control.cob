      *>--- conformance-case
      *> id: same-area-global-file-of-the-container-control
      *> rules: [SR-12.4.6.4.3-2, 2014-SR-12.4.6.2-2,
      *>    2002-SR-12.3.6.2-2, 1985-SR-VII.2.13.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of same-area-global-file-of-the-container: both
      *> files are of the program with the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16SGC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GF ASSIGN TO "A16SGCG.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  GF IS GLOBAL.
       01  GF-REC PIC X(6).
       PROCEDURE DIVISION.
       P1.
           CALL "A16SGCI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16SGCI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A16SGCI1.DAT".
           SELECT F2 ASSIGN TO "A16SGCI2.DAT".
       I-O-CONTROL.
           SAME AREA FOR F1 F2.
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
       END PROGRAM A16SGCI.
       END PROGRAM A16SGC.
