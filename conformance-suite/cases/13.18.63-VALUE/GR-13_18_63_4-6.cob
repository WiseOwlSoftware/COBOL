      *>--- conformance-case
      *> id: GR-13_18_63_4-6
      *> rules: [GR-13.18.63.4-6, 2014-GR-13.18.63.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.4 GR6 (§2014:13.18.63.3 GR6): the
      *> initialization of an item with a VALUE clause and an OCCURS
      *> clause with the DEPENDING phrase "behaves as if the value of
      *> the data item referenced by the DEPENDING phrase" "is set to
      *> the maximum number of occurrences".
      *> The content of an element beyond the current number of
      *> occurrences is undefined (§2023:13.18.38.4 GR7), so the item
      *> of the DEPENDING phrase has the value 5, the maximum, and it
      *> is described after the table: a compiler that initializes as
      *> many elements as that item counts before it has its own
      *> value leaves the later elements without theirs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 ELEM OCCURS 1 TO 5 TIMES DEPENDING ON CNT
                  PIC X(3) VALUE "ABC".
       01 CNT PIC 9 VALUE 5.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
           MOVE CNT TO CNT-E
           DISPLAY CNT-E
           DISPLAY ELEM (3)
           DISPLAY ELEM (5)
           DISPLAY GRP
           STOP RUN.
