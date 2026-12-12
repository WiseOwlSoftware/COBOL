*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb5575-rt-std-arith-32-digit-truncation
*> rules: [2002-GR-8.8.1.3.1.3-1, 2002-GR-8.8.1.3.1.3-3, 2002-GR-8.8.4.1.6.2-1, 2002-GR-14.1.3-10, 2002-SR-14.8.34.2-4, 2002-GR-14.8.34.3-2, 2002-GR-14.8.45.3-11, 2002-RV-15.6.3-1, 2002-RV-15.49.3-2, 2002-RV-15.50.3-1, 2002-RV-15.63.3-1, 2002-RV-15.64.3-1]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
*> kb/Work PB5575, the run-time arm. ARITHMETIC IS STANDARD runs on the standard intermediate data item: "a precision of
*> 32 decimal digits" in the range 10^-999 through 10^1000 - 10^968 (§2002:8.8.1.3.1.1), every sum, product and
*> quotient "the exact ... truncated to 32 significant digits" (§2002:8.8.1.3.2, §2002:8.8.1.3.4, §2002:8.8.1.3.5), and
*> ROUNDED to 31 digits where §2002:8.8.1.3.1.3 says: 1) when it is compared, 3) when it is moved to a resultant without
*> ROUNDED (§2014:8.8.1.3.1 says the same for 2014). Every expected value below is that rule applied by hand.
*>   B * 100 is 10^32: 33 digits, kept whole (the zeros are insignificant), so B * 100 + 9 has 33 digits and is cut to
*>   10^32, and minus 10^32 is 0 (the 34-digit engine this replaced gave 9).
*>   2 / 3 is .66666666666666666666666666666666 (32 sixes); times 3 is 1.9999999999999999999999999999999 (31 nines: the
*>   33-digit product cut to 32). Compared, or moved to a resultant without ROUNDED, it is rounded to 31 digits:
*>   2.000000000000000000000000000000, so the relation 2 is equal, the sign test says it is not zero, and PIC 9V9(30)
*>   holds 2.000000000000000000000000000000.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5575R.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B PIC 9(31) VALUE 1000000000000000000000000000000.
01 A PIC 9(8).
01 C PIC 9V9(30).
01 F PIC 9(2)V9(29).
01 R PIC 9(4)V9(10).
01 R30 PIC 9V9(30).
01 D3 PIC 9 VALUE 3.
01 E2 PIC 9 VALUE 2.
01 X PIC 9(5) VALUE 7.
01 N PIC 9(4) VALUE 1000.
01 PB PIC 9V9(30) VALUE 9.830388368595748906828836075983.
01 PR PIC 9(3)V9(28).
01 PS PIC 9(3)V9(28).
01 Z PIC 9 VALUE 0.
01 THIRD PIC 9V9(29) VALUE 0.33333333333333333333333333333.
01 TAB.
   05 ENT PIC 9 OCCURS 3 INDEXED BY IX.
01 XB PIC V9(31).
>>TURN EC-SIZE CHECKING ON
PROCEDURE DIVISION.
DECLARATIVES.
SEC1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
SEC1-P.
    DISPLAY "DECL=" FUNCTION EXCEPTION-STATUS (1:16)
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN-SEC SECTION.
MAIN-PARA.
*> the operations: each result truncated to 32 digits
    COMPUTE A = B * 100 + 9 - B * 100
    DISPLAY "CANCEL=" A
*> GR3: a move to a resultant without ROUNDED rounds to 31 digits first; with ROUNDED the receiver rounds the 32 digits
    COMPUTE C = E2 / D3 * D3
    DISPLAY "STORE=" C
    COMPUTE C = E2 / D3
    DISPLAY "QUOT=" C
    COMPUTE F ROUNDED = E2 / D3
    DISPLAY "ROUNDED=" F
*> GR1: a comparison rounds to 31 digits; a sign condition compares with zero
    IF E2 / D3 * D3 = 2 DISPLAY "COMPARE=EQUAL" ELSE DISPLAY "COMPARE=NOT-EQUAL" END-IF
    IF E2 / D3 * D3 IS ZERO DISPLAY "SIGN=ZERO" ELSE DISPLAY "SIGN=NOT-ZERO" END-IF
    IF B * 100 + 9 - B * 100 IS ZERO DISPLAY "SIGN2=ZERO" ELSE DISPLAY "SIGN2=NOT-ZERO" END-IF
*> §2002:8.8.1.3.6 rule 2c: PB ** 3 is ((PB * PB) * PB), every multiplication truncated to 32 digits: PB * PB is
*> 96.636535477422589672232728616631, times PB 949.97467433864546250475409034044, rounded to 31 digits for the move 949.9746743386454625047540903404
    COMPUTE PR = PB ** 3
    COMPUTE PS = (PB * PB) * PB
    DISPLAY "POW=" PR " MUL=" PS
    IF PB ** 3 = (PB * PB) * PB DISPLAY "POWCMP=EQUAL" ELSE DISPLAY "POWCMP=NOT-EQUAL" END-IF
*> the range: 10^1000 is outside it, the exception condition is the first that occurs (§2002:14.8.45.3 GR11)
    COMPUTE X = 10 ** N / Z
    DISPLAY "X=" X
*> SEARCH: the WHEN condition is evaluated by the rules of conditional expressions
    MOVE 1 TO ENT (1) MOVE 2 TO ENT (2) MOVE 3 TO ENT (3)
    SET IX TO 1
    SEARCH ENT
        AT END DISPLAY "SEARCH=NOT-FOUND"
        WHEN 2 / 3 * 3 = ENT (IX) + 1 - 1 + 1 DISPLAY "SEARCH=FOUND-AT-1"
    END-SEARCH
*> argument expressions are standard arithmetic expressions
    COMPUTE A = FUNCTION ABS(B * 100 + 9 - B * 100)
    DISPLAY "ABS=" A
    COMPUTE R = FUNCTION MEDIAN(B * 100 + 9 - B * 100, 5, 7, 9)
    DISPLAY "MEDIAN=" R
    COMPUTE R = FUNCTION MIDRANGE(B * 100 + 9 - B * 100, 10)
    DISPLAY "MIDRANGE=" R
    COMPUTE R = FUNCTION RANGE(B * 100 + 9 - B * 100, 10)
    DISPLAY "RANGE=" R
    COMPUTE R = FUNCTION REM(B * 100 + 9 - B * 100 + 7, 4)
    DISPLAY "REM=" R
    COMPUTE A = FUNCTION INTEGER(2 / 3 * 3)
    DISPLAY "INTEGER=" A
    COMPUTE R30 = FUNCTION ANNUITY(0, 3)
    DISPLAY "ANNUITY0=" R30
    COMPUTE R30 = FUNCTION ANNUITY(THIRD, 2)
    DISPLAY "ANNUITY=" R30
    COMPUTE F = FUNCTION FACTORIAL(5) / D3
    DISPLAY "FACTORIAL=" F
    COMPUTE F = FUNCTION EXP10(E2) / D3
    DISPLAY "EXP10=" F
*> GR10 of §2002:14.1.3: an argument passed by value is a standard intermediate data item moved to the formal
    COMPUTE XB = E2 / D3
    DISPLAY "DIRECT=" XB
    CALL "BVSUB" AS NESTED USING BY VALUE (E2 / D3)
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. BVSUB.
DATA DIVISION.
LINKAGE SECTION.
01 LA PIC V9(31).
PROCEDURE DIVISION USING BY VALUE LA.
    DISPLAY "BYVALUE=" LA
    GOBACK.
END PROGRAM BVSUB.
END PROGRAM PB5575R.
*>--- test
*> id: pb5575-std-arith-function-values
*> rules: [2002-GR-8.8.1.3.1.3-2, 2002-GR-14.8.2.3-2, 2002-GR-14.8.2.3-6, 2002-RV-15.8.3-1, 2002-RV-15.22.2-1, 2002-RV-15.48.3-1, 2002-RV-15.52.3-1, 2002-RV-15.60.2-1, 2002-RV-15.61.3-1, 2002-RV-15.68.3-2, 2002-RV-15.70.3-1, 2002-RV-15.71.3-1, 2002-RV-15.79.3-1, 2002-RV-15.17.3-1, 2002-RV-15.19.3-1, 2002-AR-15.36.2-1, 2002-RV-15.29.3-1, 2002-RV-15.30.3-1, 2002-RV-15.31.3-1]
*> accept: [2002]
*> portable: unverified
*>---
*> kb/Work PB5575. Under ARITHMETIC IS STANDARD the standard intermediate
*> data item holds 32 digits and each operation's result is the exact
*> result truncated to 32 significant digits (§2002:8.8.1.3.1.1,
*> §2002:8.8.1.3.2, §2002:8.8.1.3.4, §2002:8.8.1.3.5). A numeric
*> function's returned value is such an item (§2002:15.3.1), and with an
*> equivalent arithmetic expression it "shall equal the value of the
*> equivalent arithmetic expression". Every value below is that
*> expression evaluated by hand, one 32-digit truncation per operation:
*> PI is (3 + .1415926535897932384626433832795), so PI less the 29
*> decimals 3.14159265358979323846264338327 is 95E-31; E is
*> (2 + .7182818284590452353602874713526); SQRT(2) is the exact root
*> truncated to 32 digits, 1.4142135623730950488016887242096
*> (§2002:15.68.3 RV2); SUM (10 ** 30, .5, .25) is (10 ** 30 + .5) + .25,
*> whose 33-digit sum is cut to 10 ** 30 + .7; MEAN (1 2 2) is
*> 5 / 3 = 1.6666666666666666666666666666666, times 3 less 5 is -2E-31;
*> MOD (-99999999999999999999999999999997, 3) is a - 3 * INTEGER (a / 3)
*> over the 32-digit quotient -33333333333333333333333333333332, so -1;
*> VARIANCE (1 2 2) sums the truncated squares to
*> .66666666666666666666666666666665 and divides by 3, so it is
*> .22222222222222222222222222222221, and STANDARD-DEVIATION is its
*> root truncated, .47140452079103168293389624140321; PRESENT-VALUE
*> (2 1) is 1 / 3; ANNUITY (1 2) is 1 / (1 - 1 / (2 * 2)), 4 / 3 cut to
*> 32 digits; EXP (2) is FUNCTION E ** 2, which is E * E,
*> 7.3890560989306502272304274605746; EXP10 (.5) is 10 ** .5, whose value
*> is the implementor's (§2002:8.8.1.3.6 GR2e) stored in a standard
*> intermediate data item: the square root of 10 truncated to 32 digits,
*> 3.1622776601683793319988935444327; FACTORIAL (40) is 40 * 39 * ... * 1
*> with each product cut to 32 digits, 8.1591528324789773434561126959604E+47
*> (the exact 40! is 8.15915283247897734345611269596115894272E+47), so
*> divided by 10 ** 18 and less 815915283247897734345611269596 it is .04.
*> An integer argument written over 1 / K * K (145732 + 1 / K * K, which
*> this arithmetic makes 145732.99999999999999999999999999) is refused
*> at compile time since kb/Work PB5886, a quotient over an item being
*> no integer term, so no leg passes it to DATE-OF-INTEGER, DAY-OF-INTEGER
*> or INTEGER-OF-DATE. INTEGER-PART has an equivalent
*> expression and keeps .99999999999999999999999999999999, so 0. The
*> INTEGER function's argument "is not rounded" at 2002 (§2002:15.34.3
*> RV1), so INTEGER (1 / K * K) is 0, and 2014 has no such rule, so its
*> argument is rounded to 1 (15.44-INTEGER/pb5575-integer-argument-rounded-2014). ADD H TO N GIVING
*> R2 moves 10 ** 30 + .5, 32 digits, to a resultant with no ROUNDED
*> phrase, so it is rounded to 31 digits first (§2002:8.8.1.3.1.3
*> situation 3): 10 ** 30 + 1, as COMPUTE gives.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5575FN.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K   PIC 9 VALUE 3.
01 D   PIC -9V9(8).
01 D4  PIC -9(3)V9(4).
01 R   PIC S9V99.
01 RE  PIC -9.99.
01 M   PIC -9.
01 I   PIC S9(9).
01 F   PIC 99.
01 H   PIC SV9 VALUE .5.
01 N   PIC S9(31) VALUE 1000000000000000000000000000000.
01 R2  PIC S9(31).
PROCEDURE DIVISION.
    COMPUTE D = (FUNCTION PI - 3.14159265358979323846264338327) * 10 ** 29
    DISPLAY "PI " D
    COMPUTE D = (FUNCTION E - 2.71828182845904523536028747135) * 10 ** 29
    DISPLAY "E " D
    IF FUNCTION E - 2 = .7182818284590452353602874713526
        DISPLAY "E-2 EQ" ELSE DISPLAY "E-2 NE"
    END-IF
    COMPUTE D = (FUNCTION SQRT (2) - 1.41421356237309504880168872420) * 10 ** 29
    DISPLAY "SQRT " D
    COMPUTE D4 = (FUNCTION SUM (1000000000000000000000000000000 0.5 0.25)
                  - 1000000000000000000000000000000) * 100
    DISPLAY "SUM " D4
    COMPUTE R = (FUNCTION MEAN (1 2 2) * 3 - 5) * 10 ** 31
    MOVE R TO RE
    DISPLAY "MEAN " RE
    COMPUTE M = FUNCTION MOD (0 - (9999999999999999999999999999999 * 10 + 7) 3)
    DISPLAY "MOD " M
    COMPUTE D = (FUNCTION VARIANCE (1 2 2) - 0.222222222222222222222222222222) * 10 ** 30
    DISPLAY "VARIANCE " D
    COMPUTE D = (FUNCTION STANDARD-DEVIATION (1 2 2) - 0.471404520791031682933896241403) * 10 ** 30
    DISPLAY "STANDARD-DEVIATION " D
    COMPUTE D = (FUNCTION PRESENT-VALUE (2 1) - 0.333333333333333333333333333333) * 10 ** 30
    DISPLAY "PRESENT-VALUE " D
    COMPUTE D = (FUNCTION ANNUITY (1 2) - 1.33333333333333333333333333333) * 10 ** 29
    DISPLAY "ANNUITY " D
    COMPUTE D = (FUNCTION EXP (2) - 7.389056098930650227230427460574) * 10 ** 30
    DISPLAY "EXP " D
    COMPUTE D = (FUNCTION EXP10 (.5) - 3.16227766016837933199889354443) * 10 ** 29
    DISPLAY "EXP10 " D
    COMPUTE F = (FUNCTION FACTORIAL (40) / 10 ** 18 - 815915283247897734345611269596) * 100
    DISPLAY "FACTORIAL " F
    COMPUTE I = FUNCTION INTEGER-PART (1 / K * K)
    DISPLAY "INTEGER-PART " I
    COMPUTE I = FUNCTION INTEGER (1 / K * K)
    DISPLAY "INTEGER " I
    ADD H TO N GIVING R2
    DISPLAY "ADD GIVING " R2
    GOBACK.
END PROGRAM PB5575FN.
*>--- test
*> id: pb5575-rt-std-arith-before-2002
*> rules: [2002-GR-8.8.1.3.1.3-3]
*> portable: unverified
*>---
*> kb/Work PB5575. The OPTIONS paragraph and its ARITHMETIC clause are COBOL-2002 introductions (§2002:8.8.1.3 says
*> standard arithmetic is in effect "when the ARITHMETIC IS STANDARD clause is specified in the OPTIONS paragraph"), so a
*> COBOL-85 program that writes it is refused: the program of the 2002 test pb5575-rt-std-arith-32-digit-truncation
*> in miniature.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5575S.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC 9V9(5).
01 E2 PIC 9 VALUE 2.
01 D3 PIC 9 VALUE 3.
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE C = E2 / D3 * D3
    DISPLAY "C=" C
    STOP RUN.
