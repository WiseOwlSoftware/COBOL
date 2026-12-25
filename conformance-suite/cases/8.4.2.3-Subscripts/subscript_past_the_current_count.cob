      *>--- conformance-case
      *> id: subscript_past_the_current_count
      *> rules: [2002-GR-8.4.1.2.3-2, 2014-GR-8.4.1.2.3-2,
      *>    GR-8.4.2.3.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.2.3 GR2: "The highest permissible occurrence number
      *> for any given dimension of the table is the maximum number of
      *> occurrences of the item as specified in the associated OCCURS
      *> clause."
      *> The table has OCCURS 1 TO 5 DEPENDING ON N, and N is 2. The
      *> occurrence number 5 is permissible and no exception condition
      *> exists; 6 is greater than the highest one, and
      *> EC-BOUND-SUBSCRIPT is set to exist. A compiler that takes the
      *> current count for the highest number has an exception at 5 too.
       >>TURN EC-BOUND-SUBSCRIPT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBMAX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 I PIC 9.
       01 HIT PIC X.
       01 G.
          05 E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       D-P.
           MOVE "Y" TO HIT
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "N" TO HIT
           MOVE 5 TO I
           MOVE "Z" TO E (I)
           IF HIT = "Y" DISPLAY "5 RAISED"
               ELSE DISPLAY "5 PERMITTED" END-IF
           MOVE "N" TO HIT
           MOVE 6 TO I
           MOVE "Z" TO E (I)
           IF HIT = "Y" DISPLAY "6 RAISED"
               ELSE DISPLAY "6 PERMITTED" END-IF
           STOP RUN.
