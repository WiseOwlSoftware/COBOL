      *>--- conformance-case
      *> id: pb5725-turn-exception-name-repeated
      *> rules: [2002-SR-7.2.19.2-3, 2014-SR-7.3.20.2-3]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: turn_names_with_files_each_once
      *> source-format: fixed
      *>---
      *> §2002:7.2.19.2 SR3 (§2014:7.3.20.2 SR3): "No exception-name
      *> shall be specified more than once in one TURN directive." The
      *> directive names EC-I-O twice, each time with another
      *> file-name. (2023 SR3 is about the name and the file-name
      *> together and accepts it:
      *> 7.3.25-TURN/pb5725_turn_name_with_two_files.)
      *> Fails if the marked line is accepted in silence.
<<     >>TURN EC-I-O F1 EC-I-O F2 CHECKING ON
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
