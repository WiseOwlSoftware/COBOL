      *>--- conformance-case
      *> id: relative-file-described-in-the-container-only-85
      *> rules: [1985-SR-VIII.2.3.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: file-described-in-both-programs-85
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.3 SR2: "Each file-name specified in the SELECT
      *> clause must have a file description entry in the Data Division
      *> of the same program." The contained program selects the
      *> relative file F2 and does not describe it; the containing
      *> program has a file F2 of its own, whose file description entry
      *> is global. A compiler that looks for the entry in the
      *> containing program as well accepts the contained one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85NRO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F2 ASSIGN TO "R85NR2.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  F2 IS GLOBAL.
       01  F2-REC.
           05  F2-K PIC X(2).
           05  F2-V PIC X(3).
       PROCEDURE DIVISION.
       OUTER-P.
           CALL "R85NRI".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85NRI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F2 ASSIGN TO "R85NR2.DAT"
               ORGANIZATION IS RELATIVE.
       PROCEDURE DIVISION.
       INNER-P.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM R85NRI.
       END PROGRAM R85NRO.
