      *>--- conformance-case
      *> id: 2014-GR-13_18_38_3-2-2
      *> rules: [2014-GR-13.18.38.3-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.3 GR2 (OCCURS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-GR-13.18.38.3-2 a): SEARCH VARYING increments an index past the
      *> implementor range: EC-RANGE-INDEX. portable: unverified
       >>TURN EC-RANGE-INDEX CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 INDEXED BY IX.
       01 U.
          05 F PIC X OCCURS 5 INDEXED BY JX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INDEX.
       H-P.
           DISPLAY "RANGE " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS).
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "ABCDE" TO T.
           SET JX TO 9223372036854775807.
           SET IX TO 1.
           SEARCH E VARYING JX
               AT END DISPLAY "END"
               WHEN E (IX) = "C" DISPLAY "FOUND"
           END-SEARCH.
           DISPLAY "NOT RAISED".
           STOP RUN.
