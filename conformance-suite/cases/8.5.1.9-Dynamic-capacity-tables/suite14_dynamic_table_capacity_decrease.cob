      *>--- conformance-case
      *> id: suite14_dynamic_table_capacity_decrease
      *> rules: [2014-GR-8.5.1.6.3.3-p1, GR-8.5.1.9.4-p1,
      *>    2014-GR-8.5.1.6.3.4-p1, GR-8.5.1.9.5-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.6.3.3 (§2023:8.5.1.9.4): a decrease of the
      *> capacity means that "the appropriate number of higher
      *> occurrences is deleted". §2014:8.5.1.6.3.4 (§2023:8.5.1.9.5):
      *> the elementary items that a statement creates are initialized
      *> "as though they had been the subject of a statement of the
      *> form INITIALIZE" WITH FILLER ALL TO VALUE THEN TO DEFAULT.
      *> Occurrence 3 is deleted by SET C TO 1 and created again by SET
      *> C UP BY 2: it holds its VALUE, not the characters stored
      *> before. MOVE to E (4) creates occurrence 4; its first FILLER
      *> has the VALUE FV, its second, without a VALUE clause, is 00,
      *> and E keeps the character moved.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WEE531E4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  T OCCURS DYNAMIC CAPACITY IN C TO 9 INITIALIZED.
               03  FILLER PIC X(2) VALUE "FV".
               03  E PIC X VALUE "i".
               03  FILLER PIC 9(2).
       01  C-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "a" TO E (1)
           MOVE "c" TO E (3)
           DISPLAY T (1) "/" T (2) "/" T (3)
           SET C TO 1
           MOVE C TO C-E
           DISPLAY C-E
           SET C UP BY 2
           MOVE C TO C-E
           DISPLAY C-E
           DISPLAY T (1) "/" T (2) "/" T (3)
           MOVE "d" TO E (4)
           DISPLAY T (4)
           STOP RUN.
