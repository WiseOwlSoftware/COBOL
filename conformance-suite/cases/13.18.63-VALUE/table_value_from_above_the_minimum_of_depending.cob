      *>--- conformance-case
      *> id: table_value_from_above_the_minimum_of_depending
      *> rules: [SR-13.18.63.3-20, 2014-SR-13.18.63.2-17,
      *>    2002-SR-13.16.61.2-16]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR20 (2002 SR16, 2014 SR17): "Each instance of
      *> subscript-1 shall not exceed the maximum number of occurrences
      *> specified in the OCCURS clause associated with that instance."
      *> T occurs 1 TO 4: the maximum is 4, so FROM (3) is legal, and
      *> the table is initialized as if N held 4 (§2023:13.18.63.4
      *> GR6). N holds 4 and all four elements are defined: A A B B.
      *> Fails if subscript-1 is compared with 1, the minimum.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TABVDEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 4.
       01  G.
           05  T PIC X OCCURS 1 TO 4 DEPENDING ON N
               VALUES "A" FROM (1) TO (2) "B" FROM (3) TO (4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T (1) T (2) T (3) T (4)
           STOP RUN.
