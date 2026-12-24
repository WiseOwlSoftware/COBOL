      *>--- conformance-case
      *> id: pb8400-write-file-literal-cites-write
      *> rules: [SR-14.9.51.3-7, 2002-SR-14.8.47.2-7,
      *>    2014-SR-14.9.47.2-7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8400 - §2023:14.9.51.3 SR7 b) "literal-1 shall be an
      *> alphanumeric, boolean, or national literal and shall not be a
      *> figurative constant" (§2002:14.8.47.2 SR7 b), §2014:14.9.47.2
      *> SR7 b)). The numeric literal is refused with COBOL7352 at each
      *> edition, and the message cites the WRITE statement's rule alone;
      *> a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8400W.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P8400W.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
           WRITE FILE F FROM 5.
           CLOSE F.
           STOP RUN.
