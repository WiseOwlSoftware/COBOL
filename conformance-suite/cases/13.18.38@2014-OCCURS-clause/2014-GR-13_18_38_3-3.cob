      *>--- conformance-case
      *> id: 2014-GR-13_18_38_3-3
      *> rules: [2014-GR-13.18.38.3-3]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.38.3 GR3 (OCCURS clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r12 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
      *> SEARCH ALL and table SORT order keys by the comparison rules that apply,
      *> here the program collating sequence D < C < B < A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. PC PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "D" "C" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "BADC".
       01 T REDEFINES V.
          05 E OCCURS 4 TIMES ASCENDING KEY IS K INDEXED BY IX.
             10 K PIC X.
       01 J PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           SORT E.
           DISPLAY V.
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K (IX) = "D" SET J TO IX DISPLAY "D AT " J
           END-SEARCH.
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K (IX) = "A" SET J TO IX DISPLAY "A AT " J
           END-SEARCH.
           STOP RUN.
