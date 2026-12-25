*>--- conformance-case
*> id: rewrite_of_a_record_of_a_global_file_from_a_contained_program
*> rules: [SR-13.18.27.3-3, 2014-SR-13.18.27.2-3,
*>    2002-SR-13.16.25.2-3, SR-14.9.35.3-3, 2014-SR-14.9.33.2-3]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35]
*> source-format: free
*>---
*> §2023:13.18.27.3 SR3: "If the GLOBAL clause is not specified
*> in the file description entry of a containing program, the
*> file shall not be referenced directly or indirectly by any
*> input-output statements in any contained program, unless they
*> are defined as external files in each of the source elements
*> in which they are referenced."
*> The control of pb1193-rewrite-global-record-local-fd: the same
*> program with the violation removed (the file description entry
*> has the GLOBAL clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C181.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C5C181.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1 IS GLOBAL.
       01 R1 PIC X(5) GLOBAL.
       PROCEDURE DIVISION.
           OPEN OUTPUT F1
           MOVE "OUTER" TO R1
           WRITE R1
           CLOSE F1
           OPEN I-O F1
           READ F1
           CALL "C5C182"
           CLOSE F1
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C182.
       PROCEDURE DIVISION.
           MOVE "INNER" TO R1
           REWRITE R1
           EXIT PROGRAM.
       END PROGRAM C5C182.
       END PROGRAM C5C181.
