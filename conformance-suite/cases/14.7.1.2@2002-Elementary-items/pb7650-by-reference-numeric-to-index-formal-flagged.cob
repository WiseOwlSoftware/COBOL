      *>--- conformance-case
      *> id: pb7650-by-reference-numeric-to-index-formal-flagged
      *> rules: [2002-SR-14.7.1.2.1-L2.2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb7650-by-reference-numeric-to-index-formal-control
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.2.1: "If neither the formal parameter nor the
      *> argument is of class object or pointer, the conformance rules
      *> are the following", and rule 2 for "a program and the NESTED
      *> phrase is specified on the CALL statement": "the definition of
      *> the formal parameter and the definition of the argument shall
      *> have the same BLANK WHEN ZERO, JUSTIFIED, PICTURE, USAGE, and
      *> SIGN clauses". The formal F is an index data item (class
      *> index, neither object nor pointer) and the argument N is
      *> PIC 9 USAGE DISPLAY: the PICTURE and USAGE differ, so the line
      *> whose sequence number area reads << is the one violation. A
      *> compiler that exempts an index formal from rule 2 accepts it
      *> and fails. The control passes the index data item X instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7650F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 X USAGE INDEX.
       PROCEDURE DIVISION.
<<         CALL "PB7650S" AS NESTED USING BY REFERENCE N
           DISPLAY "DONE"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7650S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F USAGE INDEX.
       PROCEDURE DIVISION USING F.
           GOBACK.
       END PROGRAM PB7650S.
       END PROGRAM PB7650F.
