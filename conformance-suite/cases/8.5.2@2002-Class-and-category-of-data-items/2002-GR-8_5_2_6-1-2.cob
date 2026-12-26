      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-1-2
      *> rules: [2002-GR-8.5.2.6-1, 2014-GR-8.5.2.7-1,
      *>    GR-8.5.2.8-1,
      *>    2002-GR-13.16.58.3-9, 2014-GR-13.18.60.3-9,
      *>    GR-13.18.60.4-10]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The usage of the
      *>    operand is in the source text"}
      *> control: 2002-GR-8_5_2_6-1-2-ok
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.6 1) (§2014:8.5.2.7 1), §2023:8.5.2.8 1)): an item
      *> "explicitly or implicitly described as usage index" is of
      *> category index, so it is not numeric and is no operand of an
      *> arithmetic expression (§2002:8.8.1, §2014:8.8.1, §2023:8.8.1).
      *> Fails if an index data item is taken for an integer item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDXNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "ABCDE".
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 EXPL-IDX USAGE INDEX.
       01 N PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
           SET IX TO 3
<<         COMPUTE N = EXPL-IDX + 1
           DISPLAY N
           STOP RUN.
