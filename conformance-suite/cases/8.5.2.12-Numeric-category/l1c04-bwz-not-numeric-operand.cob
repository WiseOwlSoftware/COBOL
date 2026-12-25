      *>--- conformance-case
      *> id: l1c04-bwz-not-numeric-operand
      *> rules: [GR-8.5.2.12-1, SR-8.8.1.1-p1, 2014-GR-13.18.8.3-2,
      *>    2014-SR-8.8.1-p1, 2002-SR-8.8.1-p1,
      *>    2002-GR-13.16.8.3-2,
      *>    GR-13.18.8.4-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The BLANK WHEN
      *>    ZERO clause and the operand are in the source text"}
      *> control: l1c04_bwz_numeric_operand_control
      *> source-format: fixed
      *>---
      *> ISO §2023:8.5.2.12 GR1 — a numeric PICTURE with BLANK WHEN ZERO is
      *>   NOT a numeric data item, so it is no arithmetic operand.
      *> cite.py --check 8.5.2.12 "An elementary data item described as
      *>   numeric by its PICTURE character-string and not described
      *>   with a BLANK WHEN ZERO clause" -> OK §2023:8.5.2.12 GR1
      *> cite.py --check 8.5.2.13 "A data item described as numeric by
      *>   its PICTURE character-string and described with a BLANK WHEN
      *>   ZERO clause" -> OK §2023:8.5.2.13 GR2
      *> cite.py --check 8.8.1.1 "An arithmetic expression may be an
      *>   identifier referencing a numeric data item" -> OK §2023:8.8.1.1
      *> B is category numeric-edited, not numeric, so "B + 1" is not
      *> an arithmetic expression 8.8.1.1 admits.
      *> Fails if B is taken for a numeric item, or is de-edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(3) BLANK WHEN ZERO.
       01 R PIC 9(3).
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO B.
<<         COMPUTE R = B + 1.
           MOVE R TO E.
           DISPLAY E.
           STOP RUN.
