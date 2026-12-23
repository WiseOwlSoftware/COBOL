      *>--- conformance-case
      *> id: pb8400-rewrite-file-literal-cites-rewrite
      *> rules: [SR-14.9.35.3-10, 2002-SR-14.8.33.2-10,
      *>    2014-SR-14.9.33.2-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8400 - §2023:14.9.35.3 SR10 b) "literal-1 shall be an
      *> alphanumeric, boolean, or national literal and shall not be a
      *> figurative constant" (§2002:14.8.33.2 SR10 b), §2014:14.9.33.2
      *> SR9 b)). The numeric literal is refused with COBOL7352 at each
      *> edition, and the message cites the REWRITE statement's rule
      *> alone; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8400R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P8400R.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
           REWRITE FILE F FROM 5.
           CLOSE F.
           STOP RUN.
