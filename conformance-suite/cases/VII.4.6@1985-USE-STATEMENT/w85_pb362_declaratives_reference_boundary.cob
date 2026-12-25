      *>--- conformance-case
      *> id: w85_pb362_declaratives_reference_boundary
      *> rules: [1985-GR-VII.4.6.4-3, 1985-GR-VIII.4.8.4-3,
      *>     1985-GR-IX.4.8.4-3, 1985-GR-XIII.4.8.4-3]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   pb362_declaratives_reference_boundary, whose rows are
      *>   the later editions' successors of the 1985 rows named
      *>   in `rules`.
      *>   §1985:VII.4.6.4 GR3 "Procedure-names associated with a
      *>     USE statement may be referenced in a different
      *>     declarative section"
      *>   §1985:VIII.4.8.4 GR3 "Procedure-names associated with a
      *>     USE statement may be referenced in a different
      *>     declarative section"
      *> ISO §2023:14.9.49.3 SR4 (kb/Work PB362): "Procedure-names within a
      *> declarative section may be referenced in a different declarative
      *> section or in a nondeclarative procedure only with a PERFORM
      *> statement." The LEGAL half of the boundary, executed:
      *>   1. PERFORM DP1 THRU DP2 from the nondeclarative portion. DP1's
      *>      GO TO DP2 is a reference WITHIN its own section, which SR4
      *>      does not restrict. §2023:14.9.28.4 runs DP2's ADD, then control
      *>      returns at the end of DP2: N = 1.
      *>   2. PERFORM D1 (the section): DP1, GO TO DP2, ADD: N = 2.
      *>   3. PERFORM DP3, a paragraph of declarative section D2, whose
      *>      PERFORM DP2 references a DIFFERENT declarative section by
      *>      PERFORM, the one statement SR4 admits: N = 3.
      *> The refused half (a GO TO into a declarative section from outside
      *> it) is conformance:cases/14.9.49-USE/pb362-goto-into-declarative.
      *> EDITION: SR4 is COBOL-85's USE syntax rule, unchanged in 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB362DRB85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb362drb-f1.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       DP1.
           GO TO DP2.
       DP2.
           ADD 1 TO N.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DP3.
           PERFORM DP2.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM DP1 THRU DP2.
           MOVE N TO N-E
           DISPLAY "AFTER-RANGE N=" N-E.
           PERFORM D1.
           MOVE N TO N-E
           DISPLAY "AFTER-SECTION N=" N-E.
           PERFORM DP3.
           MOVE N TO N-E
           DISPLAY "AFTER-CROSS N=" N-E.
           STOP RUN.
