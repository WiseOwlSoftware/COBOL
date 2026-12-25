      *>--- conformance-case
      *> id: s14-delete-file-sort-merge-ok
      *> rules: [SR-14.9.10.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-31]
      *> source-format: fixed
      *>---
      *> The control of s14-delete-file-sort-merge:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DSD-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s14dsdf.dat".
           SELECT S ASSIGN TO "s14dsds.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC PIC X(4).
       SD S.
       01 SREC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DELETE FILE F
           DISPLAY "DONE"
           STOP RUN.
