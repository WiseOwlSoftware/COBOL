      *>--- conformance-case
      *> id: move_of_content_that_is_not_numeric
      *> rules: [GR-14.9.25.4-6, 2014-GR-14.9.24.3-6,
      *>    2002-GR-14.8.24.3-4]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.3 GR4 (§2014:14.9.24.3 GR6, §2023:14.9.25.4 GR6
      *> likewise): with a numeric receiving item, when "the content
      *> of the sending operand would result in a false value in a
      *> numeric class condition, the EC-DATA-INCOMPATIBLE exception
      *> condition is set to exist".
      *> The content AB1 is sent by a numeric item, which has it from a
      *> move to its group, and by an alphanumeric item; each MOVE
      *> sets the condition. The digits 012 of the same alphanumeric
      *> item set none and give 12. The receiving item is not shown
      *> after the first two, for its content is then not defined.
      *> Fails if a compiler tests one kind of sending item alone, or
      *> neither, or raises the condition for digits.
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVNOTNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 N PIC 9(3).
       01  A PIC X(3) VALUE "AB1".
       01  R PIC 9(5).
       01  E PIC ZZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-INCOMPATIBLE.
       D1-P.
           DISPLAY "  RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "AB1" TO G
           DISPLAY "NUMERIC SENDING ITEM"
           MOVE N TO R
           DISPLAY "ALPHANUMERIC SENDING ITEM"
           MOVE A TO R
           MOVE "012" TO A
           DISPLAY "DIGITS"
           MOVE A TO R
           MOVE R TO E
           DISPLAY E
           STOP RUN.
