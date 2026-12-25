      *>--- conformance-case
      *> id: 1985-SR-VII_3_4_3-2
      *> rules: [1985-SR-VII.3.4.3-2, 1985-GR-VI.4.5.4-4]
      *> flag: {kind: syntax, at: [85], conflict: "the CODE-SET
      *>    clause names an alphabet that specifies literals",
      *>    why: "both clauses are read in the source text"}
      *> control: 1985-SR-VII_3_4_3-2-control
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.4.3 SR2: "The alphabet-name clause referenced by
      *> the CODE-SET clause must not specify the literal phrase." The
      *> CODE-SET clause references A1, whose clause specifies
      *> literals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85AGF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
<<         ALPHABET A1 IS "A" THRU "Z".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85AGF1.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 CODE-SET IS A1.
       01  F1-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
