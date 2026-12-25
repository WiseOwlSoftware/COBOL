      *>--- conformance-case
      *> id: global-absent-file-closed-by-a-contained-program
      *> rules: [SR-13.18.27.3-3, 2014-SR-13.18.27.2-3,
      *>    2002-SR-13.16.25.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: global_file_closed_by_a_contained_program
      *> source-format: fixed
      *>---
      *> §2023:13.18.27.3 SR3: "If the GLOBAL clause is not specified
      *> in the file description entry of a containing program, the
      *> file shall not be referenced directly or indirectly by any
      *> input-output statements in any contained program, unless they
      *> are defined as external files in each of the source elements
      *> in which they are referenced."
      *> A contained program names a file whose file description entry
      *> has no GLOBAL clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N012.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "c5n012.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           CALL "C5N012C"
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5N012C.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CLOSE F1
           EXIT PROGRAM.
       END PROGRAM C5N012C.
       END PROGRAM C5N012.
