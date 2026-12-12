      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1989-AR-A_2_12_3-1
      *> rules: [1989-AR-A.2.12.3-1]
      *> accept: [85]
      *>---
      *> §1989:A.2.12.3 AR1 (THE DATE-OF-INTEGER FUNCTION). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(8).
       01  W-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
       P1.
           COMPUTE W = FUNCTION DATE-OF-INTEGER (1).
           MOVE W TO W-E
           DISPLAY W-E.
           COMPUTE W = FUNCTION DATE-OF-INTEGER (366).
           MOVE W TO W-E
           DISPLAY W-E.
           EXIT PROGRAM.
       END PROGRAM DOI.
      *>--- test
      *> id: g85_f35_02
      *> rules: [1989-FMT-A.2.12.2]
      *> accept: [85]
      *>---
      *> §1989:A.2.12.2 - the general format "FUNCTION DATE-OF-INTEGER
      *> ( argument-1 )": one parenthesised argument, given here as an
      *> integer literal, an integer data item and an arithmetic
      *> expression (§1989:A.2.2 AR4). §1989:A.2.3 GR3 confines an
      *> integer function to an arithmetic expression, hence COMPUTE.
      *> Values from §1989:A.2.12.3 AR1 (days succeeding 1600-12-31) and
      *> §1989:A.2.12.4 RV2 (form YYYYMMDD):
      *>   1      -> 16010101  the first day after 1600-12-31
      *>   366    -> 16020101  1601 is not a leap year (365 days)
      *>   36524  -> 17001231  1601-1700: 100*365 + 24 leap days
      *>                       (1604..1696; 1700 is not leap)
      *>   145792 -> 20000301  2000-01-01 is 146097-366+1 = 145732;
      *>                       Jan 31 + Feb 29 (2000 is leap) = 60
      *>   365 * 400 + 97 = 146097 -> 20001231, four hundred Gregorian
      *>                       years of 365 days plus 97 leap days
      *> Each leg fails if the format is refused at 85 or a date is
      *> wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3502.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-N      PIC 9(6) VALUE 366.
       01  W-D      PIC 9(8).
       01  W-D-E PIC ZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE W-D = FUNCTION DATE-OF-INTEGER (1).
           MOVE W-D TO W-D-E
           DISPLAY "D1=" W-D-E.
           COMPUTE W-D = FUNCTION DATE-OF-INTEGER (W-N).
           MOVE W-D TO W-D-E
           DISPLAY "D366=" W-D-E.
           MOVE 36524 TO W-N.
           COMPUTE W-D = FUNCTION DATE-OF-INTEGER (W-N).
           MOVE W-D TO W-D-E
           DISPLAY "D36524=" W-D-E.
           MOVE 145792 TO W-N.
           COMPUTE W-D = FUNCTION DATE-OF-INTEGER (W-N).
           MOVE W-D TO W-D-E
           DISPLAY "D145792=" W-D-E.
           COMPUTE W-D = FUNCTION DATE-OF-INTEGER (365 * 400 + 97).
           MOVE W-D TO W-D-E
           DISPLAY "D146097=" W-D-E.
           EXIT PROGRAM.
       END PROGRAM G85F3502.
      *>--- test
      *> id: 1989-GR-A_2_12_1-p1
      *> rules: [1989-GR-A.2.12.1-p1]
      *> accept: [85]
      *>---
      *> §1989:A.2.12.1 p1 (CODASYL COBOL JOURNAL OF DEVELOPMENT 1984).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-20.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> s-20 probe date-of-integer-85: DATE-OF-INTEGER value; type integer (accepted where an integer argument is required)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDATEOF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(8)V9(6).
       01 I PIC S9(9).
       01 N PIC S9(9).
       01 X PIC X(30).
       01 A1 PIC A(3) VALUE "ABC".
       01 A2 PIC A(3) VALUE "ABD".
       01 OK PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P0.
           COMPUTE I = FUNCTION DATE-OF-INTEGER(1).
           IF I = 16010101
               DISPLAY "OK   DATE-OF-INTEGER value 1"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL DATE-OF-INTEGER value 1"
           END-IF.
           COMPUTE I = FUNCTION DATE-OF-INTEGER(145732).
           IF I = 20000101
               DISPLAY "OK   DATE-OF-INTEGER value 2"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL DATE-OF-INTEGER value 2"
           END-IF.
           COMPUTE I = FUNCTION MOD(FUNCTION DATE-OF-INTEGER(145732) 7).
           IF I = 2
               DISPLAY "OK   DATE-OF-INTEGER is an integer operand"
           ELSE
               MOVE 0 TO OK
               DISPLAY "FAIL DATE-OF-INTEGER is an integer operand"
           END-IF.
           IF OK = 1 DISPLAY "PASS" ELSE DISPLAY "FAIL".
           EXIT PROGRAM.
       END PROGRAM PDATEOF.
      *>--- test
      *> id: w85_l1_date_of_integer_standard_form
      *> rules: [1989-RV-A.2.12.4-1, 1989-RV-A.2.12.4-2]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   l1_date_of_integer_standard_form, whose rows are the
      *>   later editions' successors of the 1985 rows named in
      *>   `rules`.
      *>   §1989:A.2.12.4 RV1 "The returned value represents the
      *>     ISO Standard date equivalent of the integer specified
      *>     in"
      *>   §1989:A.2.12.4 RV2 "The returned value is in the form
      *>     (YYYYMMDD) where YYYY represents a year in"
      *> ISO §2023:15.22.4 RV1/r2 — DATE-OF-INTEGER's returned value IS the standard
      *> date equivalent of argument-1, in the form (YYYYMMDD).
      *>
      *> DERIVED FROM THE RULE TEXT ALONE, never from what the compiler prints.
      *> r1: "The returned value represents the standard date equivalent of the
      *> integer specified in argument-1." r2: "The returned value is in the form
      *> (YYYYMMDD) where YYYY represents a year in the Gregorian calendar; MM
      *> represents the month of that year; and DD represents the day of that
      *> month."
      *> The equivalence is fixed by §2023:15.5.2 — "A value in integer date form is a
      *> positive integer that represents a number of days succeeding December 31,
      *> 1600, in the Gregorian calendar" on "a starting date of Monday, January 1,
      *> 1601" — over the calendar §2023:15.5.1 names ("the Gregorian calendar as
      *> described in ISO 8601-1:2019, 4.2.1"), whose Note gives the leap rule:
      *> divisible by four, EXCEPT a century, EXCEPT a century divisible by 400.
      *>
      *> ⛔ THE ENDPOINTS ARE THE STANDARD'S OWN. §2023:15.5.2: the value "shall be
      *> greater than zero and shall be less than or equal to the value of FUNCTION
      *> INTEGER-OF-DATE (99991231), which is 3,067,671." So 1 is 1601-01-01 (the
      *> starting date) and 3,067,671 is 9999-12-31 — two values the spec states
      *> rather than two values a run reported.
      *>
      *> THE THREE LEAP BRANCHES, chosen so no two agree by accident:
      *>   1155     = 1,154 days after 1601-01-01 -> 1604-02-29 (÷4, not a century)
      *>   145791   -> 2000-02-29                 (a century ÷ 400: IS a leap year)
      *>   36218/36219 -> 1700-02-28 and 1700-03-01, CONSECUTIVE integers, which is
      *>                  how "1700 has no February 29" is visible in the answer
      *>                  rather than merely absent from it (÷100, not ÷400).
      *>   143951   -> 1995-02-15, a mid value whose MM and DD are both non-zero
      *>                  and non-degenerate.
      *> r2's THREE COMPONENTS are then read back out of the mid value by INVERTING
      *> §2023:15.46.3 AR1's composition of this very form: "Argument-1 shall be an
      *> integer of the form YYYYMMDD, whose value is obtained from the calculation
      *> (YYYY * 10,000) + (MM * 100) + DD", the three fields §2023:15.5.3 names. Its
      *> inverse is exactly YYYY = INTEGER(D8 / 10000),
      *> MM = INTEGER(MOD(D8, 10000) / 100), DD = MOD(D8, 100).
      *> ⚠ THE ANCHOR IS NOT §2023:15.23.4 RV1, though that clause writes the same two
      *> spellings. Its argument-1 is DATE-TO-YYYYMMDD's, which §2023:15.23.1 defines as
      *> the SIX-digit form YYmmdd and §2023:15.23.3 AR1 caps below 1000000 — there
      *> INTEGER(argument-1/10000) yields a TWO-digit YY, not a four-digit year, so
      *> it answers a different question about a different value. (A real clause
      *> that answers a different question is the citation failure this file was
      *> corrected for; the composition above is the one that decomposes eight
      *> digits.)
      *> A golden that only printed 19950215 would pin the DIGITS without pinning
      *> that they are a year, a month and a day in that order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DOI0185.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D8  PIC 9(8).
       01 YY4 PIC 9(4).
       01 MM2 PIC 9(2).
       01 DD2 PIC 9(2).
       01  D8-E PIC ZZZZZZZ9.
       01  YY4-E PIC ZZZ9.
       01  MM2-E PIC Z9.
       01  DD2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
      *> §2023:15.5.2's two endpoints, stated by the standard itself.
           COMPUTE D8 = FUNCTION DATE-OF-INTEGER(1)
           MOVE D8 TO D8-E
           DISPLAY "E-MIN=" D8-E
           COMPUTE D8 = FUNCTION DATE-OF-INTEGER(3067671)
           MOVE D8 TO D8-E
           DISPLAY "E-MAX=" D8-E
      *> §2023:15.5.1 Note, branch 1: 1604 is divisible by four and is not a century.
           COMPUTE D8 = FUNCTION DATE-OF-INTEGER(1155)
           MOVE D8 TO D8-E
           DISPLAY "LEAP4=" D8-E
      *> branch 3: 2000 is a century divisible by four hundred — a leap year.
           COMPUTE D8 = FUNCTION DATE-OF-INTEGER(145791)
           MOVE D8 TO D8-E
           DISPLAY "LEAP400=" D8-E
      *> branch 2: 1700 is a century NOT divisible by four hundred, so these two
      *> consecutive integer dates straddle a February 29 that does not exist.
           COMPUTE D8 = FUNCTION DATE-OF-INTEGER(36218)
           MOVE D8 TO D8-E
           DISPLAY "C100A=" D8-E
           COMPUTE D8 = FUNCTION DATE-OF-INTEGER(36219)
           MOVE D8 TO D8-E
           DISPLAY "C100B=" D8-E
      *> a mid value, then r2's YYYY / MM / DD read back out of it.
           COMPUTE D8 = FUNCTION DATE-OF-INTEGER(143951)
           MOVE D8 TO D8-E
           DISPLAY "MID=" D8-E
           COMPUTE YY4 = FUNCTION INTEGER(D8 / 10000)
           COMPUTE MM2 =
               FUNCTION INTEGER(FUNCTION MOD(D8, 10000) / 100)
           COMPUTE DD2 = FUNCTION MOD(D8, 100)
           MOVE YY4 TO YY4-E
           DISPLAY "MID-YYYY=" YY4-E
           MOVE MM2 TO MM2-E
           DISPLAY "MID-MM=" MM2-E
           MOVE DD2 TO DD2-E
           DISPLAY "MID-DD=" DD2-E
           EXIT PROGRAM.
       END PROGRAM L1DOI0185.
