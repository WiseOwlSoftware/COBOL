      *>--- conformance-case
      *> id: table21_10_arg_control
      *> rules: [RV-15.6-T21.10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.10): "CHAR-NATIONAL |
      *> Int1 | Nat | Character in position argument-1 of the national
      *> program collating sequence"
      *> The control of table21_10_arg_refused: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "1234".
       01 R PIC S9(9)V9(9).
       01 NR PIC N.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR-NATIONAL(66) TO NR
           DISPLAY "OK"
           STOP RUN.
