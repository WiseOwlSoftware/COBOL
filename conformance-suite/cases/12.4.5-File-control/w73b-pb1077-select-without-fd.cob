      *>--- conformance-case
      *> id: w73b-pb1077-select-without-fd
      *> rules: [2014-SR-12.4.4.2-3, 2002-SR-12.3.4.2-3, SR-12.4.5.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: select_in_a_function_and_in_a_program
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.2 SR3 (§2014:12.4.4.2 SR3 and §2002:12.3.4.2 SR3
      *> the same): each file-name of a SELECT clause shall have a file
      *> description entry or a sort-merge file description entry "in the
      *> file section of the factory, function, object, or program in
      *> which the SELECT clause is specified". The program selects F2
      *> and does not describe it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73BSR3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "w73b_sr3a.dat".
<<         SELECT F2 ASSIGN TO "w73b_sr3b.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(10).
       PROCEDURE DIVISION.
           OPEN OUTPUT F2.
           CLOSE F2.
           STOP RUN.
