      *>--- conformance-case
      *> id: perform-later-exception-name-of-file-not-io-control
      *> rules: [SR-14.9.28.3-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of perform-later-exception-name-of-file-not-io:
      *> the same program with an exception-name that begins with
      *> EC-I-O in the second pair.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFXLN-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pfxlnf.dat".
           SELECT G ASSIGN TO "pfxlng.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(5).
       FD G.
       01 G-R PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM
               DISPLAY "BODY"
           WHEN EC-I-O-AT-END FILE F EC-I-O-INVALID-KEY FILE G
               DISPLAY "A"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
