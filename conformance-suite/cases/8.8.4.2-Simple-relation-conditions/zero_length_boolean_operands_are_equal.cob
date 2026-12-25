      *>--- conformance-case
      *> id: zero_length_boolean_operands_are_equal
      *> rules: [GR-8.8.4.2.8-1, 2014-GR-8.8.4.1.1.7-1,
      *>    2002-GR-8.8.4.1.1.7-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.1.1.7 GR1 (§2014:8.8.4.1.1.7, §2023:8.8.4.2.8):
      *> "Two zero-length operands are equal." G and H are bit groups
      *> of as many positions as NG and NH say, and are compared as
      *> elementary bit items.
      *> Line 1: 1010 and 1001 differ. Line 2: without a position each,
      *> they are equal, though the areas still differ. Line 3: H has
      *> the position 1; G is extended with a boolean zero (GR2), so
      *> they are unequal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1ZLBEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NG PIC 9 VALUE 4.
       01  NH PIC 9 VALUE 4.
       01  G GROUP-USAGE BIT.
           05  GT PIC 1 OCCURS 0 TO 4 DEPENDING ON NG.
       01  H GROUP-USAGE BIT.
           05  HT PIC 1 OCCURS 0 TO 4 DEPENDING ON NH.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"1010" TO G
           MOVE B"1001" TO H
           PERFORM COMPARE-P
           MOVE 0 TO NG NH
           PERFORM COMPARE-P
           MOVE 1 TO NH
           PERFORM COMPARE-P
           STOP RUN.
       COMPARE-P.
           IF G = H DISPLAY "EQUAL" ELSE DISPLAY "UNEQUAL" END-IF.
