      *>--- conformance-case
      *> id: l1c04_bwz_numeric_operand_control
      *> rules: [GR-8.5.2.12-1, SR-8.8.1.1-p1, 2014-SR-8.8.1-p1,
      *>    2002-SR-8.8.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c04-bwz-not-numeric-operand: B has no BLANK
      *> WHEN ZERO clause, so it is "An elementary data item described
      *> as numeric by its PICTURE character-string and not described
      *> with a BLANK WHEN ZERO clause" (§2023:8.5.2.12 GR1), and an
      *> operand of an arithmetic expression (§2023:8.8.1.1). 5 + 1
      *> is 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(3).
       01 R PIC 9(3).
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO B.
           COMPUTE R = B + 1.
           MOVE R TO E.
           DISPLAY E.
           STOP RUN.
