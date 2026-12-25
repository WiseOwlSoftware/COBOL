      *>--- conformance-case
      *> id: delete-file-later-file-sort-merge
      *> rules: [SR-14.9.10.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: delete-file-later-file-sort-merge-ok
      *> requires: [A.3-31]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.3 SR3: "The file description entry associated
      *> with the DELETE FILE statement shall not be a sort-merge file
      *> description entry." The first file of the marked line has a
      *> file description entry, the second a sort-merge file
      *> description entry. Fails if only the first file-name is
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELFSM.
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
<<         DELETE FILE F S
           DISPLAY "DONE"
           STOP RUN.
