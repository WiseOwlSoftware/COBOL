      *>--- conformance-case
      *> id: 2002-GR-14_8_34_3-6
      *> rules: [2002-GR-14.8.34.3-6, 2014-GR-14.9.34.3-6, 2002-GR-14.8.34.3-1, 2014-GR-14.9.34.3-1,
      *>    2002-GR-14.5.12.1.5-T14.79]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:14.8.34.3 GR6 (SEARCH statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-RANGE-SEARCH-NO-MATCH CHECKING ON
      *> §2002:14.8.34.3 GR6 b): the keys 500,300,100,400,200 violate
      *> GR5 a) and no occurrence satisfies K (IX) = 150, so
      *> EC-RANGE-SEARCH-NO-MATCH is set to exist; with no AT END its
      *> declarative runs, then control passes to the end of the SEARCH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR6BEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL-VALS PIC X(15) VALUE "500300100400200".
       01 TBL-AREA REDEFINES TBL-VALS.
           05 ENT OCCURS 5 TIMES
                  ASCENDING KEY IS K
                  INDEXED BY IX.
               10 K PIC 9(3).
       PROCEDURE DIVISION.
       DECLARATIVES.
       NM SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-SEARCH-NO-MATCH.
       NM-P.
           DISPLAY "NOMATCH-DECL".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           SEARCH ALL ENT
               WHEN K (IX) = 150
                   DISPLAY "FOUND"
           END-SEARCH
           DISPLAY "AFTER1"
           STOP RUN.
