      *>--- conformance-case
      *> id: set_index_beyond_the_index_range
      *> rules: [2014-GR-14.9.35.3-2, 2014-GR-14.9.35.3-4,
      *>    GR-14.9.39.4-2, GR-14.9.39.4-4]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR2 and GR4 (§2014:14.9.35.3 GR2 and GR4):
      *> where the value is outside the limit of general rule 2 of
      *> 13.18.38, "the EC-RANGE-INDEX exception condition is set to
      *> exist", "the execution of the SET statement is unsuccessful"
      *> and "the content of the receiving operand is unchanged".
      *> The implementor specifies the range of an index. BIG is a
      *> number of 31 nines, far beyond a range that an index of any
      *> processor has.
      *> EXPRESSION: SET IX TO an arithmetic expression. ITEM: SET IX TO
      *> an identifier. UP and DOWN: UP BY and DOWN BY. Each time the
      *> declarative is executed, and IX still refers to the second
      *> element, b.
      *> Fails if the condition is not raised, or if the index is
      *> changed, for example to a value cut to its size.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIXBIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T VALUE "abcde".
          05 E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 BIG PIC 9(31) VALUE 9999999999999999999999999999999.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       D-P.
           DISPLAY "EC-RANGE-INDEX"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           SET IX TO 2
           SET IX TO BIG - 1
           DISPLAY "EXPRESSION " E (IX)
           SET IX TO BIG
           DISPLAY "ITEM " E (IX)
           SET IX UP BY BIG
           DISPLAY "UP " E (IX)
           SET IX DOWN BY BIG
           DISPLAY "DOWN " E (IX)
           STOP RUN.
