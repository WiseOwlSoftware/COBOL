      *>--- conformance-case
      *> id: initialize-an-item-beneath-a-depending-table-85
      *> rules: [1985-SR-VI.6.17.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.3 SR4: "The description of the data item
      *> referenced by identifier-1 or any items subordinate to
      *> identifier-1 may not contain the DEPENDING phrase of the OCCURS
      *> clause."
      *> TX and TN are subordinate to T, which has the phrase; their own
      *> descriptions do not contain it, so both are identifier-1. N is
      *> 2 and G is A1B2: TX (2) becomes a space and TN (1) becomes 0.
      *> Fails if an item is refused for the phrase of an item above it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIBODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  G.
           05  T OCCURS 1 TO 3 TIMES DEPENDING ON N.
               10  TX PIC X.
               10  TN PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A1B2" TO G.
           INITIALIZE TX (2) TN (1).
           DISPLAY "[" G "]".
           STOP RUN.
