      *>--- conformance-case
      *> id: pb7906_inserted_subject_evaluated_anew
      *> rules: [GR-8.8.4.12.4-1, GR-8.8.4.13-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7906 - the subject inserted into an abbreviated
      *> relation condition is evaluated with that condition.
      *> 8.8.4.12.4 GR1: "The effect of using abbreviations is as if
      *> the last preceding stated subject were inserted in place of
      *> the omitted subject"; 8.8.4.13 GR2: "Values are established
      *> for arithmetic expressions and functions if and when the
      *> conditions containing them are evaluated." COBOL-2002:
      *> 8.8.4.2.4.3 GR1 and 8.8.4.3 GR2, the same words.
      *> The function displays its argument, adds 1 to the external
      *> item N and returns the argument. N is 1 before each leg.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   1 f(3) = 1 OR f(3) = 2 OR f(3) = 3: three evaluations.
      *>   2 the first relation is true and ends the OR level: one.
      *>   3 N = 9 is false, so f(1) = 2 is not evaluated; the inserted
      *>     subject of OR 1 is, and f(1) = 1 is true.
      *>   4 T(f(2)) = 1 OR T(f(2)) = 2: the subscript is of each.
      *>   5 the written-out form of 1, for comparison.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7906F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB7906F-X PIC 9 EXTERNAL.
       01 W PIC X.
       LINKAGE SECTION.
       01 V PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING V RETURNING R.
           MOVE V TO W
           DISPLAY "f" W " " WITH NO ADVANCING
           ADD 1 TO PB7906F-X
           MOVE V TO R
           GOBACK.
       END FUNCTION PB7906F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7906ABB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7906F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB7906F-X PIC 9 EXTERNAL.
       01 T-G VALUE "123".
          05 T PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 1 TO PB7906F-X  DISPLAY "1 " WITH NO ADVANCING
           IF PB7906F(3) = 1 OR 2 OR 3
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           MOVE 1 TO PB7906F-X  DISPLAY "2 " WITH NO ADVANCING
           IF PB7906F(3) = 3 OR 2 OR 1
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           MOVE 1 TO PB7906F-X  DISPLAY "3 " WITH NO ADVANCING
           IF PB7906F-X = 9 AND PB7906F(1) = 2 OR 1
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           MOVE 1 TO PB7906F-X  DISPLAY "4 " WITH NO ADVANCING
           IF T(PB7906F(2)) = 1 OR 2
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           MOVE 1 TO PB7906F-X  DISPLAY "5 " WITH NO ADVANCING
           IF PB7906F(3) = 1 OR PB7906F(3) = 2 OR PB7906F(3) = 3
               DISPLAY "T" ELSE DISPLAY "F" END-IF
           STOP RUN.
       END PROGRAM PB7906ABB.
