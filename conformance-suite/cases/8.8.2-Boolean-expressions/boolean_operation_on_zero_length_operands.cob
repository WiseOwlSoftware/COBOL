      *>--- conformance-case
      *> id: boolean_operation_on_zero_length_operands
      *> rules: [GR-8.8.2-9, 2014-GR-8.8.2-7, 2014-GR-8.8.2-8,
      *>    GR-8.8.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.8.2 GR7 and §2023:8.8.2 GR9: "If the operands of a
      *> Boolean operation are of zero-length, the result will be of
      *> zero-length", and "Lengths are established for each boolean
      *> operation, including unary operations". G and H are bit groups
      *> of as many positions as NG and NH say.
      *> Line 1: G and H have none, so G B-OR H has none, and its B-NOT
      *> has none; stored in R, no position leaves four zeros. A result
      *> of one position or more, or of the four that the tables can
      *> have, gives a 1.
      *> Line 2: H has two, stored now, 01; G is extended to 00; the result is 01,
      *> its B-NOT 10, stored as 1000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1ZLBOP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NG PIC 9 VALUE 4.
       01  NH PIC 9 VALUE 4.
       01  G GROUP-USAGE BIT.
           05  GT PIC 1 OCCURS 0 TO 4 DEPENDING ON NG.
       01  H GROUP-USAGE BIT.
           05  HT PIC 1 OCCURS 0 TO 4 DEPENDING ON NH.
       01  R PIC 1(4) VALUE B"0110".
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"0101" TO G
           MOVE B"0110" TO H
           MOVE 0 TO NG NH
           COMPUTE R = B-NOT (G B-OR H)
           MOVE R TO X
           DISPLAY X
           MOVE 2 TO NH
           MOVE B"01" TO H
           COMPUTE R = B-NOT (G B-OR H)
           MOVE R TO X
           DISPLAY X
           STOP RUN.
