      *>--- conformance-case
      *> id: later-entry-that-starts-in-area-a-85-control
      *> rules: [1985-SR-IV.7.3.3-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of later-entry-that-starts-in-area-a-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENTA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-1 ASSIGN TO "sentaf1.dat".
           SELECT F-2 ASSIGN TO "sentaf2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F-1.
       01  F-REC PIC X(4).
       FD  F-2.
       01  G-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "TWO ENTRIES".
           STOP RUN.
