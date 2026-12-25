      *>--- conformance-case
      *> id: delete-file-later-file-sort-merge-ok
      *> rules: [SR-14.9.10.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-31]
      *> source-format: fixed
      *>---
      *> The control of delete-file-later-file-sort-merge: both files
      *> have a file description entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELFSM-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "delfsmf.dat".
           SELECT G ASSIGN TO "delfsmg.dat".
           SELECT S ASSIGN TO "delfsms.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC PIC X(4).
       FD G.
       01 GREC PIC X(4).
       SD S.
       01 SREC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DELETE FILE F G
           DISPLAY "DONE"
           STOP RUN.
