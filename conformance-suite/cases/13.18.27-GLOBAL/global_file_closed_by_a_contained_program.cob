      *>--- conformance-case
      *> id: global_file_closed_by_a_contained_program
      *> rules: [SR-13.18.27.3-3, 2014-SR-13.18.27.2-3,
      *>    2002-SR-13.16.25.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR3: "If the GLOBAL clause is not specified
      *> in the file description entry of a containing program, the
      *> file shall not be referenced directly or indirectly by any
      *> input-output statements in any contained program, unless they
      *> are defined as external files in each of the source elements
      *> in which they are referenced."
      *> The control of
      *> global-absent-file-closed-by-a-contained-program: the same
      *> program with the violation removed (the file description entry
      *> has the GLOBAL clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C201.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c5n012.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS GLOBAL.
       01 R1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           CALL "C5C202"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C202.
       PROCEDURE DIVISION.
       MAIN-P.
           CLOSE F1
           EXIT PROGRAM.
       END PROGRAM C5C202.
       END PROGRAM C5C201.
