      *>--- conformance-case
      *> id: constant_condition_uses_no_collating_sequence
      *> rules: [GR-7.3.8.3-2, 2014-GR-7.3.7.2-2, 2002-GR-7.2.7.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.3.8.3 GR2 (§2014:7.3.7.2, §2002:7.2.7.2): "For a simple
      *> relation condition where the operands are not numeric or
      *> boolean, no collating sequence is used for the comparison."
      *> The collating sequence of the program gives "A" and "a" one
      *> position, so the IF statement finds an item holding "a" equal
      *> to one holding "A". The IF directive compares the encodings,
      *> which differ.
      *> Fails if the directive uses the collating sequence of the
      *> program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCECOLL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ONE-CASE.
       SPECIAL-NAMES.
           ALPHABET ONE-CASE IS "A" ALSO "a".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC X VALUE "A".
       01 SMALL PIC X VALUE "a".
       PROCEDURE DIVISION.
       MAIN-P.
           IF BIG = SMALL
               DISPLAY "STATEMENT EQUAL"
           ELSE
               DISPLAY "STATEMENT NOT EQUAL"
           END-IF
       >>IF "A" = "a"
           DISPLAY "DIRECTIVE EQUAL"
       >>ELSE
           DISPLAY "DIRECTIVE NOT EQUAL"
       >>END-IF
           STOP RUN.
