      *>--- conformance-case
      *> id: table21_10_arg_refused
      *> rules: [RV-15.6-T21.10]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.10): "CHAR-NATIONAL |
      *> Int1 | Nat | Character in position argument-1 of the national
      *> program collating sequence"
      *> The one violation is the line marked in the draft header: the
      *> function result or argument is of the wrong class for its
      *> position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "1234".
       01 R PIC S9(9)V9(9).
       01 NR PIC N.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR-NATIONAL(X) TO NR
           STOP RUN.
