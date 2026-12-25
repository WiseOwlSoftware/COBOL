      *>--- conformance-case
      *> id: turn-duplicate-name-with-file
      *> rules: [SR-7.3.25.3-3, 2002-SR-7.2.19.2-3,
      *>    2014-SR-7.3.20.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: turn_names_with_files_each_once
      *> source-format: fixed
      *>---
      *> §2023:7.3.25.3 SR3: "No exception-name-1 and file-name-1
      *> combination shall be specified more than once in a TURN
      *> directive." (§2014:7.3.20.2 SR3 and §2002:7.2.19.2 SR3: no
      *> exception-name.) EC-I-O with F1 is written twice, in two
      *> groups and in two letter cases.
      *> Fails if the marked line is accepted in silence.
<<     >>TURN EC-I-O F1 F2 EC-SIZE EC-I-O f1 CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNDUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "turndup1.dat" ORGANIZATION SEQUENTIAL.
           SELECT F2 ASSIGN TO "turndup2.dat" ORGANIZATION SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X"
           STOP RUN.
