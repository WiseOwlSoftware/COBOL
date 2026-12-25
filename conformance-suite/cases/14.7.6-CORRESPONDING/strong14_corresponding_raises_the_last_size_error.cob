      *>--- conformance-case
      *> id: strong14_corresponding_raises_the_last_size_error
      *> rules: [GR-14.7.6-p5, 2014-GR-14.7.5-p5, 2014-GR-14.7.5-p3,
      *>    GR-14.7.6-p3]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-3, A.3-19, A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.7.6 p5 (§2014:14.7.5 p5): without the SIZE ERROR
      *> phrase, "the level-3 EC-SIZE exception condition for the last
      *> of the implied statements that raised a size error condition
      *> is set to exist after all of the implied statements are
      *> completed". The implied statements run in the order of the
      *> elements of the group after CORRESPONDING. The sum of the two
      *> BIG items is larger than any standard-decimal intermediate
      *> data item holds: EC-SIZE-OVERFLOW. The sum of the two SMALL
      *> items has two digits: EC-SIZE-TRUNCATION. The two senders have
      *> them in opposite orders, and LAST-1 is added after both. A
      *> compiler that keeps the first condition prints the two names
      *> the other way round; one that stops at a condition does not
      *> add LAST-1.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14CLSE.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 BIG USAGE FLOAT-DECIMAL-34.
          05 SMALL PIC 9 VALUE 9.
          05 LAST-1 PIC 9 VALUE 1.
       01 G2.
          05 SMALL PIC 9 VALUE 9.
          05 BIG USAGE FLOAT-DECIMAL-34.
          05 LAST-1 PIC 9 VALUE 1.
       01 G3.
          05 BIG USAGE FLOAT-DECIMAL-34.
          05 SMALL PIC 9 VALUE 5.
          05 LAST-1 PIC 9 VALUE 0.
       01 E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       D-1-P.
           DISPLAY FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE 9.0E+6144 TO BIG OF G1 BIG OF G2 BIG OF G3
           ADD CORRESPONDING G1 TO G3
           MOVE LAST-1 OF G3 TO E
           DISPLAY "FIRST " E
           ADD CORRESPONDING G2 TO G3
           MOVE LAST-1 OF G3 TO E
           DISPLAY "SECOND " E
           STOP RUN.
