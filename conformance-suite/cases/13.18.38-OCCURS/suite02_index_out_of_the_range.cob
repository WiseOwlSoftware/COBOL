      *>--- conformance-case
      *> id: suite02_index_out_of_the_range
      *> rules: [2002-GR-13.16.36.3-2, 2014-GR-13.18.38.3-2,
      *>    GR-13.18.38.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.4 GR2 (§2014:13.18.38.3 GR2,
      *> §2002:13.16.36.3 GR2): the range of an index includes at
      *> least the values for the occurrence numbers 1 - integer-2
      *> through 2 * integer-2, and when a statement creates a
      *> value outside the range the implementor allows, "the
      *> EC-RANGE-INDEX exception condition is set to exist". The
      *> table has five elements, so -4 and 10 are in every range,
      *> and the PERFORM statements reach them without the
      *> condition. Then 40 SET statements add to the index more
      *> than 64 bits can hold.
      *> A compiler that keeps the index within 1 to 5 raises the
      *> condition in the first two loops, and one that lets the
      *> index wrap around does not raise it in the third.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02IOR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  E PIC 9(2) OCCURS 5 INDEXED BY IX.
       01  SEEN PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-RANGE SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       D-P.
           MOVE "Y" TO SEEN
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           PERFORM VARYING IX FROM 5 BY -3 UNTIL IX < -3
               CONTINUE
           END-PERFORM
           IF IX = -4
               DISPLAY "LOW -4 " SEEN
           END-IF
           PERFORM VARYING IX FROM 1 BY 3 UNTIL IX > 9
               CONTINUE
           END-PERFORM
           IF IX = 10
               DISPLAY "HIGH 10 " SEEN
           END-IF
           PERFORM 40 TIMES
               SET IX UP BY 999999999999999999
           END-PERFORM
           DISPLAY "OUTSIDE " SEEN
           STOP RUN.
