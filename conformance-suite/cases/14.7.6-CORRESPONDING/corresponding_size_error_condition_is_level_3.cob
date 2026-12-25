      *>--- conformance-case
      *> id: corresponding_size_error_condition_is_level_3
      *> rules: [2002-GR-14.6.5-p5, 2014-GR-14.7.5-p5, GR-14.7.6-p5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.6.5: "if the SIZE ERROR phrase is not specified and
      *> any of the implied statements raises a size error condition,
      *> the level-3 EC-SIZE exception condition for the last of the
      *> implied statements that raised a size error condition is set
      *> to exist after all of the implied statements are completed."
      *> The implied ADD of B (5 to 7, one digit) is the only one that
      *> raises the size error condition. The implied ADD of C comes
      *> after it and raises none. So the condition is that of B: the
      *> absolute value exceeds the largest value of the item, which
      *> is EC-SIZE-TRUNCATION (§2002:14.6.4). When it is set, C has
      *> its sum. In 2002 no other level-3 condition can come from an
      *> implied ADD or SUBTRACT of numeric items.
      *> Fails if the condition is the level-2 EC-SIZE, if the
      *> completion of C clears it, or if it is set before C.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRSL3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
          05 A PIC 9 VALUE 1.
          05 B PIC 9 VALUE 5.
          05 C PIC 9 VALUE 2.
       01 DST.
          05 A PIC 9 VALUE 3.
          05 B PIC 9 VALUE 7.
          05 C PIC 9 VALUE 4.
       01 ED PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SZ SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SZ-1.
           DISPLAY FUNCTION EXCEPTION-STATUS.
           MOVE C OF DST TO ED.
           DISPLAY "C=" ED.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           ADD CORRESPONDING SRC TO DST.
           MOVE A OF DST TO ED.
           DISPLAY "A=" ED.
           STOP RUN.
