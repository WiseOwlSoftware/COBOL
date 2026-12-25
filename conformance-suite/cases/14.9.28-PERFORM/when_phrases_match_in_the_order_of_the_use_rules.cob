      *>--- conformance-case
      *> id: when_phrases_match_in_the_order_of_the_use_rules
      *> rules: [GR-14.9.28.4-17]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.28.4 GR17: "The rules for determining a match are
      *> specified in General rules 3a to 3g of the USE statement."
      *> (§2023:14.9.49.4 GR3.) Each READ raises the at end condition,
      *> and every WHEN phrase of its PERFORM matches it; the phrase
      *> that ranks higher stands later, so a compiler that takes them
      *> in the order of the source text runs the other.
      *> 1: a level-3 name before levels 2 and 1 (e, f, g). 2: level 2
      *> before level 1 (f, g). 3: level 2 with a file-name before
      *> level 3 without one (d, e). 4: with a file-name, level 3
      *> before level 2 (c, d). 5: the open mode before a name with a
      *> file-name (b, c). 6: the file-name before the open mode (a,
      *> b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WHENORD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "whenord.dat" FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       >>TURN EC-ALL CHECKING ON
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F
           PERFORM READ-1
           PERFORM READ-2
           PERFORM READ-3
           PERFORM READ-4
           PERFORM READ-5
           PERFORM READ-6
           STOP RUN.
       READ-1.
           OPEN INPUT F
           PERFORM
               READ F
           WHEN EC-ALL
               DISPLAY "1 LEVEL 1: WRONG"
           WHEN EC-I-O
               DISPLAY "1 LEVEL 2: WRONG"
           WHEN EC-I-O-AT-END
               DISPLAY "1 LEVEL 3"
           END-PERFORM
           CLOSE F.
       READ-2.
           OPEN INPUT F
           PERFORM
               READ F
           WHEN EC-ALL
               DISPLAY "2 LEVEL 1: WRONG"
           WHEN EC-I-O
               DISPLAY "2 LEVEL 2"
           END-PERFORM
           CLOSE F.
       READ-3.
           OPEN INPUT F
           PERFORM
               READ F
           WHEN EC-I-O-AT-END
               DISPLAY "3 NO FILE: WRONG"
           WHEN EC-I-O FILE F
               DISPLAY "3 LEVEL 2 AND FILE"
           END-PERFORM
           CLOSE F.
       READ-4.
           OPEN INPUT F
           PERFORM
               READ F
           WHEN EC-I-O FILE F
               DISPLAY "4 LEVEL 2 AND FILE: WRONG"
           WHEN EC-I-O-AT-END FILE F
               DISPLAY "4 LEVEL 3 AND FILE"
           END-PERFORM
           CLOSE F.
       READ-5.
           OPEN INPUT F
           PERFORM
               READ F
           WHEN EC-I-O-AT-END FILE F
               DISPLAY "5 NAME AND FILE: WRONG"
           WHEN EXCEPTION INPUT
               DISPLAY "5 OPEN MODE"
           END-PERFORM
           CLOSE F.
       READ-6.
           OPEN INPUT F
           PERFORM
               READ F
           WHEN EXCEPTION INPUT
               DISPLAY "6 OPEN MODE: WRONG"
           WHEN EXCEPTION F
               DISPLAY "6 FILE"
           END-PERFORM
           CLOSE F.
