      *>--- conformance-case
      *> id: created_and_filled_elements_have_spaces_not_their_value
      *> rules: [2014-GR-8.5.1.6.3.5.1-p3, 2014-GR-8.5.1.6.3.5.3-p1,
      *>    GR-14.6.9.2-p3, GR-14.6.9.4-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.6.3.5.1 p3 (§2023:14.6.9.2): where the receiving
      *> table has a minimum capacity higher than its current capacity,
      *> "further elements are created and filled with spaces".
      *> §2014:8.5.1.6.3.5.3 (§2023:14.6.9.4): in a group that a MOVE
      *> space fills, "each element of the dynamic table is space filled
      *> and the current capacity of the dynamic table is unaffected".
      *> The elements of MT have a VALUE clause and the INITIALIZED
      *> phrase, so an element that a receiving subscript creates in
      *> between has VVV (§2014:8.5.1.6.3.4, §2023:8.5.1.9.5): line 1.
      *> 2  the table of the sender has one element, and the minimum
      *>    capacity of MT is 3: two elements are created, with spaces.
      *> 3  the sender ends before the table: MT is in the excess part
      *>    (§2014:14.9.24.3 GR9, §2023:14.9.25.4 GR9), so its four
      *>    elements stay and have spaces.
      *> Fails if an element is created or filled with its VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SPNOTVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GS.
           05  SH PIC X(2) VALUE "HH".
           05  ST PIC X(3) OCCURS DYNAMIC CAPACITY IN CS FROM 1.
       01  GF.
           05  FH PIC X(2) VALUE "FF".
       01  GM.
           05  MH PIC X(2) VALUE "MM".
           05  MT PIC X(3) VALUE "VVV"
                  OCCURS DYNAMIC CAPACITY IN CM FROM 3 INITIALIZED.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "XXX" TO MT (5)
           DISPLAY "1 " MH "[" MT (4) "][" MT (5) "]"
           MOVE "AAA" TO ST (1)
           MOVE GS TO GM
           IF CM = 3 DISPLAY "2 CAPACITY 3"
           ELSE DISPLAY "2 CAPACITY NOT 3" END-IF
           DISPLAY "2 " MH "[" MT (1) "][" MT (2) "][" MT (3) "]"
           MOVE "XXX" TO MT (1) MT (2) MT (3) MT (4)
           MOVE GF TO GM
           IF CM = 4 DISPLAY "3 CAPACITY 4"
           ELSE DISPLAY "3 CAPACITY NOT 4" END-IF
           DISPLAY "3 " MH "[" MT (1) "][" MT (2) "][" MT (3)
               "][" MT (4) "]"
           STOP RUN.
