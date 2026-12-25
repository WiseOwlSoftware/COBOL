      *>--- conformance-case
      *> id: same-sort-merge-area-external-file-85
      *> rules: [1985-SR-XI.2.5.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: same-sort-merge-area-external-file-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.2.5.3 SR2: "File-name-1 and file-name-2 may not
      *> reference an external file connector." The clause has the word
      *> SORT-MERGE, and file-name-2 is the external file F2.
      *> Fails if the rule is checked in the clauses with RECORD and
      *> SORT alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SSMEXT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "ssmexts.dat".
           SELECT F1 ASSIGN TO "ssmext1.dat".
           SELECT F2 ASSIGN TO "ssmext2.dat".
       I-O-CONTROL.
<<         SAME SORT-MERGE AREA FOR S1 F2.
       DATA DIVISION.
       FILE SECTION.
       SD  S1.
       01  S1-REC PIC X(5).
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2 IS EXTERNAL.
       01  F2-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
