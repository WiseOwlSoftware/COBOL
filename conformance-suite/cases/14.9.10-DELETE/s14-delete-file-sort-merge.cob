      *>--- conformance-case
      *> id: s14-delete-file-sort-merge
      *> rules: [SR-14.9.10.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: s14-delete-file-sort-merge-ok
      *> requires: [A.3-31]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.3 SR3: the file of a DELETE FILE is not described
      *> by a sort-merge description entry. S is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14DSD.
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
<<         DELETE FILE S
           DISPLAY "DONE"
           STOP RUN.
