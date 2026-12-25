      *>--- conformance-case
      *> id: search_varying_leaves_the_index_range
      *> rules: [2002-GR-13.16.36.3-2, 2014-GR-13.18.38.3-2,
      *>    GR-13.18.38.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:13.16.36.3 GR2 (§2014:13.18.38.3 GR2, §2023:13.18.38.4
      *> GR2): an index may be modified by a PERFORM VARYING statement,
      *> a SEARCH statement and a SET statement; if "one of these
      *> statements creates a value for the index that is outside the
      *> range of the values allowed by the implementor, the
      *> EC-RANGE-INDEX exception condition is set to exist".
      *> SET statements with falling powers of ten bring JX to the last
      *> value of the implementor's range, POS. The SEARCH of E then
      *> increments JX with IX, since JX is the index of another table:
      *> no element is Z, so JX passes the end of the range. A compiler
      *> that checks the new value in SET and PERFORM alone lets JX
      *> wrap around and prints SEARCH N.
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M30SVI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  E PIC X OCCURS 3 INDEXED BY IX.
       01  R2.
           05  E2 PIC X OCCURS 3 INDEXED BY JX.
       01  STP PIC 9(18) VALUE 100000000000000000.
       01  POS PIC 9(25) VALUE 1.
       01  SEEN PIC X VALUE "N".
       01  K PIC 999.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       D-P.
           MOVE "Y" TO SEEN
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "ABC" TO R
           SET JX TO 1
           PERFORM UNTIL STP = 0
               MOVE "N" TO SEEN
               PERFORM VARYING K FROM 1 BY 1 UNTIL SEEN = "Y"
                   OR K > 500
                   SET JX UP BY STP
                   IF SEEN = "N" ADD STP TO POS END-IF
               END-PERFORM
               SET JX TO POS
               DIVIDE 10 INTO STP
           END-PERFORM
           MOVE "N" TO SEEN
           SET JX TO POS
           DISPLAY "LAST VALUE " SEEN
           SET IX TO 1
           SEARCH E VARYING JX
               AT END CONTINUE
               WHEN E (IX) = "Z" DISPLAY "FOUND"
           END-SEARCH
           DISPLAY "SEARCH " SEEN
           STOP RUN.
