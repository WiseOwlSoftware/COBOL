      *>--- conformance-case
      *> id: delete-file-two-names-nested-in-exception-perform-ok
      *> rules: [SR-14.9.10.3-4]
      *> accept: {from: 2023}
      *> requires: [A.3-31]
      *> source-format: fixed
      *>---
      *> The control of
      *> delete-file-two-names-nested-in-exception-perform: two DELETE
      *> FILE statements, each with one file-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELFNE-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "delfne1.dat".
           SELECT F2 ASSIGN TO "delfne2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               IF N = 0
                   DELETE FILE F1 DELETE FILE F2
               END-IF
           WHEN EC-I-O
               DISPLAY "A"
           END-PERFORM.
           DISPLAY "DONE"
           STOP RUN.
