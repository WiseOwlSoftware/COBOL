      *>--- conformance-case
      *> id: search-all-in-the-program-collating-sequence-85
      *> rules: [1985-GR-VI.5.8.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.4 GR4: "The ascending or descending order is
      *> determined according to the rules for the comparison of
      *> operands." The keys are nonnumeric, so their order is that of
      *> the program collating sequence, in which D is before C, C
      *> before B and B before A. The table DCBA is therefore in
      *> ascending order, and SEARCH ALL finds each key at its place.
      *> Fails if the search compares the keys in the native sequence:
      *> it turns to the wrong half of the table and finds no more than
      *> the key it looks at first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006SA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "D" "C" "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 4 TIMES ASCENDING KEY IS K INDEXED BY IX.
               10  K PIC X.
       01  WANTED PIC X VALUE "D".
       01  POS PIC 9.
       01  POS-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "D" TO K (1).
           MOVE "C" TO K (2).
           MOVE "B" TO K (3).
           MOVE "A" TO K (4).
           MOVE "D" TO WANTED.
           PERFORM FIND-P.
           MOVE "C" TO WANTED.
           PERFORM FIND-P.
           MOVE "B" TO WANTED.
           PERFORM FIND-P.
           MOVE "A" TO WANTED.
           PERFORM FIND-P.
           STOP RUN.
       FIND-P.
           SEARCH ALL E
               AT END DISPLAY WANTED " NOT FOUND"
               WHEN K (IX) = WANTED
                   SET POS TO IX
                   MOVE POS TO POS-E
                   DISPLAY WANTED " AT " POS-E.
