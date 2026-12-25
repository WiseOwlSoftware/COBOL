      *>--- conformance-case
      *> id: write_of_a_record_of_a_global_file_from_a_contained_program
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
      *> The control of pb1193-write-global-record-local-fd: the same
      *> program with the violation removed (the file description entry
      *> has the GLOBAL clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C095.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C5C095.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS GLOBAL.
       01 R1 PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           CALL "C5C096"
           CLOSE F1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C096.
       PROCEDURE DIVISION.
           MOVE "INNER" TO R1
           WRITE R1
           EXIT PROGRAM.
       END PROGRAM C5C096.
       END PROGRAM C5C095.
