      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-3-3
      *> rules: [2014-SR-12.4.4.2-3, 2002-SR-12.3.4.2-3, SR-12.4.5.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select_in_a_function_and_in_a_program
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR3 (§2014:12.4.4.2 SR3 and §2002:12.3.4.2 SR3
      *> the same): each file-name of a SELECT clause shall have a file
      *> description entry or a sort-merge file description entry "in the
      *> file section of the factory, function, object, or program in
      *> which the SELECT clause is specified". The function selects F
      *> and does not describe it.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S021FNB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
<<         SELECT F ASSIGN TO "s021f.dat".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DUMMY PIC X.
       LINKAGE SECTION.
       01 R PIC X.
       PROCEDURE DIVISION RETURNING R.
           MOVE "A" TO R.
       END FUNCTION S021FNB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M8.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021M8.
