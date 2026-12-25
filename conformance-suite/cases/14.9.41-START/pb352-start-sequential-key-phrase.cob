      *>--- conformance-case
      *> id: pb352-start-sequential-key-phrase
      *> rules: [SR-14.9.41.3-2, 2014-SR-14.9.37.2-2,
      *>    2002-SR-14.8.37.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb352-start-sequential-no-phrase-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.41.3 SR2 (§2014:14.9.37.2 SR2, §2002:14.8.37.2 SR2):
      *> "If the organization of the file referenced by file-name-1 is
      *> sequential, either the FIRST or the LAST phrase shall be
      *> specified." SQF is sequential and the statement has the KEY
      *> phrase in their place. Fails if only a START statement without
      *> any phrase is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P352KYPH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "p352kyph.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD SQF.
       01 SQ-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQF
           MOVE "AAAAA" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQF
           OPEN INPUT SQF
<<         START SQF KEY IS = SQ-REC END-START
           CLOSE SQF
           DISPLAY "DONE"
           STOP RUN.
