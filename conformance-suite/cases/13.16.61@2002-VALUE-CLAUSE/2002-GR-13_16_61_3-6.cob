      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-6
      *> rules: [2002-GR-13.16.61.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR6: the initialization of an item that is
      *> associated with a variable-occurrence data item "behaves as
      *> if the value of the data item referenced by the DEPENDING ON
      *> phrase" "is set to the maximum number of occurrences", and a
      *> value of that item itself "is considered to be placed in the
      *> data item after the variable-occurrence data item is
      *> initialized". H is the table with its count in the same
      *> group, G the table with its count described after it.
      *> The content of an element beyond the current number of
      *> occurrences is undefined (§2002:13.16.36.3 GR7), so the item
      *> of the DEPENDING phrase has the value 5, the maximum, and it
      *> is described after the table: a compiler that initializes as
      *> many elements as that item counts before it has its own
      *> value leaves the later elements without theirs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 H.
          05 M PIC 9 VALUE 5.
          05 U OCCURS 1 TO 5 DEPENDING ON M.
             10 F PIC X VALUE "B".
       01 G.
          05 T OCCURS 1 TO 5 DEPENDING ON N.
             10 E PIC X VALUE "A".
       01 N PIC 9 VALUE 5.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           MOVE N TO N-E
           DISPLAY N-E.
           DISPLAY H.
           DISPLAY G.
           STOP RUN.
