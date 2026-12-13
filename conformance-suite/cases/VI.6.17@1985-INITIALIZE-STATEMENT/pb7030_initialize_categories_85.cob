      *>--- conformance-case
      *> id: pb7030_initialize_categories_85
      *> rules: [1985-SR-VI.6.17.3-3, 1985-SR-VI.6.17.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.3 SR3 - a category appears once in a REPLACING
      *> phrase: ALPHABETIC, ALPHANUMERIC, NUMERIC and NUMERIC-EDITED
      *> each once below (the optional word DATA in two of them).
      *> SR4 - the group G and its subordinate items have no OCCURS
      *> DEPENDING (C is a fixed table of two). §1985:VI.6.17.4 GR2 -
      *> every elementary item of a category named is set as if by a
      *> MOVE of the replacement, including each occurrence of a table
      *> item: A (PIC 999) 007, B (PIC X(3)) ZZZ, AL (PIC AA) QQ, NE
      *> (PIC ZZ9) "  3", C(1) and C(2) (PIC 99) 07 each, so DISPLAY G
      *> (L1) shows 007ZZZQQ  30707. GR5 - without REPLACING, numeric
      *> and numeric edited items are set to zeros and alphabetic and
      *> alphanumeric ones to spaces: L2 shows 000 then three spaces, two
      *> spaces, "  0" and 0000, i.e. 000 + 7 spaces + 0 + 0000. GR2a - a
      *> REPLACING for one category leaves the others as they are: L3,
      *> after B is set to ZZZ, C to 55 and A to 123 again, INITIALIZE
      *> G REPLACING NUMERIC BY 9 gives A 009 and C 09 09, leaves B ZZZ
      *> and the blank AL, and leaves the numeric edited NE as "  0"
      *> (a different category), so DISPLAY G shows 009ZZZ    00909.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC 999.
           05  B PIC X(3).
           05  AL PIC AA.
           05  NE PIC ZZ9.
           05  C PIC 99 OCCURS 2.
       PROCEDURE DIVISION.
       P1.
           MOVE 123 TO A.
           MOVE "ABC" TO B.
           MOVE "XY" TO AL.
           MOVE 9 TO NE.
           MOVE 55 TO C (1).
           MOVE 55 TO C (2).
           INITIALIZE G REPLACING ALPHABETIC BY "QQ"
               ALPHANUMERIC DATA BY "ZZZ" NUMERIC BY 7
               NUMERIC-EDITED DATA BY 3.
           DISPLAY "L1 " G.
           INITIALIZE G.
           DISPLAY "L2 " G.
           MOVE "ZZZ" TO B.
           MOVE 55 TO C (1).
           MOVE 55 TO C (2).
           MOVE 123 TO A.
           INITIALIZE G REPLACING NUMERIC BY 9.
           DISPLAY "L3 " G.
           STOP RUN.
