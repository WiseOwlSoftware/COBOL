      *>--- conformance-case
      *> id: suite14_set_index_to_outside_range
      *> rules: [2014-GR-14.9.35.3-2, GR-14.9.39.4-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.35.3 GR2 a 1 b (§2023:14.9.39.4 GR2): when the
      *> value of arithmetic-expression-1 is outside the range of the
      *> index, "the EC-RANGE-INDEX exception condition is set to
      *> exist", "the execution of the SET statement is unsuccessful
      *> and" "the content of the receiving operand is unchanged".
      *> The range is the implementor's (§2014:A.1 item 117); it is
      *> that of a signed 64-bit integer here (docs/conformance,
      *> DOC-A.1-128), so this test is of WiseOwl alone. N * 100 is 10
      *> to the power 19, beyond it; I still refers to occurrence 2.
      *> No program shows the arms for an identifier-2 (a 2 a) and for
      *> an index-name-2 of another table (a 3 b) here: every index
      *> data item and every index has the same range, so no content of
      *> one is outside that of the other.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W7B9ABBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           02  E PIC X OCCURS 5 TIMES INDEXED BY I.
       01  N PIC 9(18) VALUE 100000000000000000.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       D-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "ABCDE" TO T
           SET I TO 2
           SET I TO N * 100
           DISPLAY E (I)
           STOP RUN.
