      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-2-3
      *> rules: [2014-SR-12.4.4.2-2, 2002-SR-12.3.4.2-2, SR-12.4.5.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select_in_a_function_and_in_a_program
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR2 (§2014:12.4.4.2 SR2 and §2002:12.3.4.2 SR2
      *> the same): "A given file-name may be specified in only one
      *> SELECT clause within a factory, function, object, or program."
      *> The function selects F twice.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S021FNA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s021f.dat".
<<         SELECT F ASSIGN TO "s021f2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           MOVE "A" TO R.
       END FUNCTION S021FNA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M4.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021M4.
