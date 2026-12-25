      *>--- conformance-case
      *> id: 1985-GR-VI_5_15_6-5
      *> rules: [1985-GR-VI.5.15.6-5]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR5: the initialization of an item that is
      *> associated with a variable occurrence data item behaves as
      *> if the item of the DEPENDING ON phrase held the maximum
      *> number of occurrences. G has a value and holds the table.
      *> The content of an element beyond the current number of
      *> occurrences is undefined (§1985:VI.5.8.4 GR2), so the item
      *> of the DEPENDING phrase has the value 5, the maximum, and it
      *> is described after the table: a compiler that initializes as
      *> many elements as that item counts before it has its own
      *> value leaves the later elements without theirs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G VALUE "ABCDE".
           05  E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       77  N PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       P1.
           DISPLAY E (5).
           DISPLAY G.
           STOP RUN.
