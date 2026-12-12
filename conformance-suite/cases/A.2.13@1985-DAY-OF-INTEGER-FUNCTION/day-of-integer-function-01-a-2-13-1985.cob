      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_13_3-1
      *> rules: [1989-AR-A.2.13.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.13.3 AR1 (THE DAY-OF-INTEGER FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DOITEST.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  W-DATE PIC 9(7).
       01  W-DATE-E PIC ZZZZZZ9.
000600 PROCEDURE DIVISION.
000700 MAIN-PARA.
000800     COMPUTE W-DATE = FUNCTION DAY-OF-INTEGER (1).
           MOVE W-DATE TO W-DATE-E
000900     DISPLAY W-DATE-E.
001000     COMPUTE W-DATE = FUNCTION DAY-OF-INTEGER (366).
           MOVE W-DATE TO W-DATE-E
001100     DISPLAY W-DATE-E.
001200     EXIT PROGRAM.
       END PROGRAM DOITEST.
      *>--- test
      *> id: g85_f34_04
      *> rules: [1989-FMT-A.2.13.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.13.2 - FUNCTION DAY-OF-INTEGER ( argument-1 ),
      *> argument-1 as a literal, an identifier and an arithmetic
      *> expression. §1989:A.2.13.3 AR1: days succeeding December 31,
      *> 1600, so day 1 is 1 Jan 1601; 1601 and 1602 have 365 days (not
      *> divisible by 4). §1989:A.2.13.4 RV2: the form YYYYDDD. Hence
      *> 365 -> 1601365, 730 -> 1602365, 731 -> 1603001. A line fails if
      *> the format is refused or the conversion is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3404.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D  PIC 9(7).
       01  N  PIC 9(4) VALUE 730.
       01  D-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE D = FUNCTION DAY-OF-INTEGER ( 365 ).
           MOVE D TO D-E
           DISPLAY "DOI-LIT=" D-E.
           COMPUTE D = FUNCTION DAY-OF-INTEGER ( N ).
           MOVE D TO D-E
           DISPLAY "DOI-ID=" D-E.
           COMPUTE D = FUNCTION DAY-OF-INTEGER ( N + 1 ).
           MOVE D TO D-E
           DISPLAY "DOI-EXPR=" D-E.
           EXIT PROGRAM.
       END PROGRAM G85F3404.
      *>--- test
      *> id: g85_f35_03
      *> rules: [1989-RV-A.2.13.4-1, 1989-RV-A.2.13.4-2]
      *> accept: [85]
      *>---
      *> §1989:A.2.13.4 RV1 - "The returned value represents the Julian
      *> equivalent of the integer specified in argument-1." and
      *> §1989:A.2.13.4 RV2 - "an integer of the form (YYYYDDD) where
      *> YYYY represents a year in the Gregorian calendar and DDD
      *> represents the day of that year." Argument-1 counts days
      *> succeeding 1600-12-31 (§1989:A.2.13.3 AR1).
      *> RV1 (the Julian equivalent of the given day), lines J...:
      *>   59     -> 1601059  31 (Jan) + 28 (Feb 1601) = 1601-02-28
      *>   36524  -> 1700365  100*365 + 24 leap days; 1700 not leap
      *>   36525  -> 1701001
      *>   145792 -> 2000061  2000-03-01: 31 + 29 + 1 (2000 is leap)
      *>   146098 -> 2001001
      *>   146097 -> 2000366  400 Gregorian years end on day 366
      *> RV2 (the YYYYDDD shape), line SPLIT: 146097's value, seen
      *> through a 9(4) year and 9(3) day, gives YYYY=2000 and DDD=366.
      *> A leg fails if a leap rule, the day count or the form is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3503.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-N      PIC 9(6).
       01  W-J      PIC 9(7).
       01  W-JR     REDEFINES W-J.
           05  W-YYYY PIC 9(4).
           05  W-DDD  PIC 9(3).
       01  W-J-E PIC ZZZZZZ9.
       01  W-YYYY-E PIC ZZZ9.
       01  W-DDD-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-J = FUNCTION DAY-OF-INTEGER (59).
           MOVE W-J TO W-J-E
           DISPLAY "J59=" W-J-E.
           MOVE 36524 TO W-N.
           COMPUTE W-J = FUNCTION DAY-OF-INTEGER (W-N).
           MOVE W-J TO W-J-E
           DISPLAY "J36524=" W-J-E.
           COMPUTE W-J = FUNCTION DAY-OF-INTEGER (W-N + 1).
           MOVE W-J TO W-J-E
           DISPLAY "J36525=" W-J-E.
           MOVE 145792 TO W-N.
           COMPUTE W-J = FUNCTION DAY-OF-INTEGER (W-N).
           MOVE W-J TO W-J-E
           DISPLAY "J145792=" W-J-E.
           MOVE 146097 TO W-N.
           COMPUTE W-J = FUNCTION DAY-OF-INTEGER (W-N + 1).
           MOVE W-J TO W-J-E
           DISPLAY "J146098=" W-J-E.
           COMPUTE W-J = FUNCTION DAY-OF-INTEGER (W-N).
           MOVE W-J TO W-J-E
           DISPLAY "J146097=" W-J-E.
           MOVE W-YYYY TO W-YYYY-E
           MOVE W-DDD TO W-DDD-E
           DISPLAY "SPLIT YYYY=" W-YYYY-E " DDD=" W-DDD-E.
           EXIT PROGRAM.
       END PROGRAM G85F3503.
