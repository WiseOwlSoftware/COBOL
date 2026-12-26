      *>--- conformance-case
      *> id: subtract_corresponding_size_error_after_all_items
      *> rules: [2002-GR-14.6.5-p5, 2014-GR-14.7.5-p5, GR-14.7.6-p5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.6.5 (§2014:14.7.5, §2023:14.7.6): "For the arithmetic
      *> statements with the CORRESPONDING phrase, if the SIZE ERROR
      *> phrase is not specified and any of the implied statements
      *> raises a size error condition, the level-3 EC-SIZE exception
      *> condition for the last of the implied statements that raised a
      *> size error condition is set to exist after all of the implied
      *> statements are completed."
      *> SUBTRACT CORRESPONDING takes A 1 from 3, B -5 from 7 and C 2
      *> from 6. The result 12 does not fit in the one digit of B:
      *> EC-SIZE-TRUNCATION. When the condition is set, C has its
      *> result, 4. The procedure runs once, and A is 2.
      *> Fails if SUBTRACT raises the condition at B (C is still 6) or
      *> raises none.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRSUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC.
           05  A PIC 9 VALUE 1.
           05  B PIC S9 VALUE -5.
           05  C PIC 9 VALUE 2.
       01  DST.
           05  A PIC 9 VALUE 3.
           05  B PIC 9 VALUE 7.
           05  C PIC 9 VALUE 6.
       01  ED PIC X.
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
       MAIN-S SECTION.
       M-1.
           SUBTRACT CORRESPONDING SRC FROM DST.
           MOVE A OF DST TO ED.
           DISPLAY "A=" ED.
           STOP RUN.
