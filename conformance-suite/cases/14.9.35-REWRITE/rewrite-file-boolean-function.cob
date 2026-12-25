      *>--- conformance-case
      *> id: rewrite-file-boolean-function
      *> rules: [SR-14.9.35.3-8, 2002-SR-14.8.33.2-8,
      *>    2014-SR-14.9.33.2-7]
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5579-rewrite-file-numeric-function-control
      *>---
      *> §2014:14.9.33.2 SR7: "If identifier-1 references a function and
      *> the FILE phrase is specified, identifier-1 shall reference an
      *> alphanumeric or national function." (§2023:14.9.35.3 SR8,
      *> §2002:14.8.33.2 SR8.) BOOLEAN-OF-INTEGER is a boolean function,
      *> which the REWRITE statement without the FILE phrase may name. A
      *> compiler that uses the rule of that form here accepts the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWFBOOL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWFBOOL.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
<<         REWRITE FILE F FROM FUNCTION BOOLEAN-OF-INTEGER (5, 8).
           CLOSE F.
           STOP RUN.
