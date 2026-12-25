      *>--- conformance-case
      *> id: 2014-GR-13_18_38_3-3
      *> rules: [2014-GR-13.18.38.3-3, 2002-GR-13.16.36.3-3,
      *>    GR-13.18.38.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.3 GR3 (§2002:13.16.36.3 GR3,
      *> §2023:13.18.38.4 GR3): "The associated collating sequence for
      *> the order is determined by the rules for comparison of operands
      *> that apply to the condition specified in the WHEN phrase of the
      *> SEARCH statement." It is the program collating sequence, where
      *> D < C < B < A. SORT puts the keys in that order, and in it each
      *> key is found by SEARCH ALL. Fails if the table is searched by
      *> halves in the native order, where D is after C and A before it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "D" "C" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 4 TIMES ASCENDING KEY IS K INDEXED BY IX.
             10 K PIC X.
       01 J PIC 99.
       01 JE PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "B" TO K (1).
           MOVE "A" TO K (2).
           MOVE "D" TO K (3).
           MOVE "C" TO K (4).
           SORT E.
           DISPLAY K (1) K (2) K (3) K (4).
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K (IX) = "D"
                   SET J TO IX
                   MOVE J TO JE
                   DISPLAY "D AT " JE
           END-SEARCH.
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K (IX) = "A"
                   SET J TO IX
                   MOVE J TO JE
                   DISPLAY "A AT " JE
           END-SEARCH.
           STOP RUN.
