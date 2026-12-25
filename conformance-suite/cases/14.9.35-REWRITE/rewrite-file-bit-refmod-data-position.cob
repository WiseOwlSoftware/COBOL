      *>--- conformance-case
      *> id: rewrite-file-bit-refmod-data-position
      *> rules: [SR-14.9.35.3-7, 2002-SR-14.8.33.2-7,
      *>    2014-SR-14.9.33.2-6]
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5640-rewrite-file-bit-refmod-data-length-control
      *>---
      *> ISO 14.9.35.3 SR7 a): the reference modification of a bit data
      *> item after the FILE phrase consists of only fixed-point numeric
      *> literals or arithmetic expressions of them. The marked line
      *> breaks it: the leftmost position is the data item L.
      *> Fails if only the length is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWBITPOS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWBITPOS.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(1).
       WORKING-STORAGE SECTION.
       01 L PIC 9(2) VALUE 8.
       01 BG.
          05 B8 PIC 1(16) BIT VALUE B"1111111100000000".
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
<<         REWRITE FILE F FROM B8(L:8).
           CLOSE F.
           STOP RUN.
