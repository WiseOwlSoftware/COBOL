      *>--- conformance-case
      *> id: delete-file-two-names-nested-in-exception-perform
      *> rules: [SR-14.9.10.3-4]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: delete-file-two-names-nested-in-exception-perform-ok
      *> requires: [A.3-31]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.3 SR4: "A DELETE FILE statement that specifies
      *> more than one file-name shall not be specified in
      *> imperative-statement-1 in an exception-checking PERFORM
      *> statement." The statement of the marked line stands in an IF
      *> statement of imperative-statement-1. Fails if only the
      *> statements directly in imperative-statement-1 are checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELFNE.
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
<<                 DELETE FILE F1 F2
               END-IF
           WHEN EC-I-O
               DISPLAY "A"
           END-PERFORM.
           DISPLAY "DONE"
           STOP RUN.
