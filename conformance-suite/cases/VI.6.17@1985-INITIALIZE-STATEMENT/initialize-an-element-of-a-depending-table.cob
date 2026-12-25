      *>--- conformance-case
      *> id: initialize-an-element-of-a-depending-table
      *> rules: [1985-SR-VI.6.17.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: initialize-an-element-of-a-depending-table-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.3 SR4: "The description of the data item
      *> referenced by identifier-1 or any items subordinate to
      *> identifier-1 may not contain the DEPENDING phrase of the OCCURS
      *> clause."
      *> The description of identifier-1 itself contains the phrase; it
      *> has no subordinate item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITOEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  G.
           05  T PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO G.
<<         INITIALIZE T (1).
           DISPLAY T (1) T (2).
           STOP RUN.
