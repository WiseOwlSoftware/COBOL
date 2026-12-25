      *>--- conformance-case
      *> id: apply-commit-later-file-of-another-element
      *> rules: [SR-12.4.6.3.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: apply-commit-later-file-of-another-element-control
      *> requires: [A.3-6, A.4.3]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.3.3 SR1: "File-name-1 shall be specified in the
      *> FILE-CONTROL paragraph of the source element that contains
      *> this clause." The clause names two files. The first is a file
      *> of the contained program itself, the second one of the program
      *> that contains it.
      *> Fails if only the first file-name of the clause is looked up.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTER-F ASSIGN TO "m420aclo.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD  OUTER-F.
       01  OUTER-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420ACLI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INNER-F ASSIGN TO "m420acli.dat"
               ORGANIZATION IS RELATIVE.
       I-O-CONTROL.
<<         APPLY COMMIT ON INNER-F OUTER-F.
       DATA DIVISION.
       FILE SECTION.
       FD  INNER-F.
       01  INNER-REC PIC X(10).
       PROCEDURE DIVISION.
       SUB-P.
           GOBACK.
       END PROGRAM M420ACLI.
       END PROGRAM M420ACL.
