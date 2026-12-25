      *>--- conformance-case
      *> id: first-entry-that-starts-in-area-a-85-control
      *> rules: [1985-SR-IV.7.3.3-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of first-entry-that-starts-in-area-a-85: the entry
      *> begins in area B, in character position 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FENTAC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-1 ASSIGN TO "fentaf.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F-1.
       01  F-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "FIRST ENTRY".
           STOP RUN.
