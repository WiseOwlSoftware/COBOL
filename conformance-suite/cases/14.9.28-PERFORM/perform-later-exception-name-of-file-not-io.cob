      *>--- conformance-case
      *> id: perform-later-exception-name-of-file-not-io
      *> rules: [SR-14.9.28.3-16]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: perform-later-exception-name-of-file-not-io-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.3 SR16: "If file-name-2 is specified,
      *> exception-name-2 shall begin with the COBOL characters
      *> 'EC-I-O'." The format repeats exception-name-2 FILE
      *> file-name-2; the second exception-name-2 of the phrase is
      *> EC-SIZE.
      *> Fails if only the first pair is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PFXLN.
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
<<         WHEN EC-I-O-AT-END FILE F EC-SIZE FILE G
               DISPLAY "A"
           END-PERFORM
           DISPLAY "DONE"
           STOP RUN.
