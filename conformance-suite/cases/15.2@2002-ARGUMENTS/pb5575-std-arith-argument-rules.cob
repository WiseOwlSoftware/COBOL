      *>--- conformance-case
      *> id: pb5575-std-arith-argument-rules
      *> rules: [2002-AR-15.2-5, 2002-AR-15.2-9, 2002-AR-15.8.2-2,
      *>     2002-AR-15.37.2-1, 2002-AR-15.43.2-2, 2002-RV-15.47.3-2,
      *>     2002-RV-15.51.3-2, 2002-AR-15.52.2-2, 2002-AR-15.81.2-1,
      *>     2002-AR-15.81.2-2, 2002-AR-15.81.2-4, 2002-AR-15.81.2-6,
      *>     2002-RV-15.81.3-2, 2002-AR-15.69.2-5, 2002-RV-15.35.3-1,
      *>    2014-GR-8.8.1.3.1.3.4-p1, 2014-GR-8.8.1.1-1,
      *>    2014-GR-8.8.1.1-3, 2014-AR-15.3-9, 2014-AR-15.3-5,
      *>    2014-AR-15.79.2-6, 2014-AR-15.93.2-4, 2014-AR-15.60.2-2]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-8, 2014-A.3-19, 2014-A.4.2, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: its SC leg declares ORDER TABLE "ISO 14651_2020_TABLE1", whose allowable
      *>   content the implementor specifies (§2002:12.2.6.3 GR17).
      *> kb/Work PB5575 - under ARITHMETIC IS STANDARD an argument that is
      *> an arithmetic expression is the value of that expression in the
      *> 32-digit standard intermediate data item (§2002:15.2 AR5 "The
      *> value of the arithmetic expression, including operational sign,
      *> is used in determining the value of the function"; AR9 the same
      *> for a numeric argument), each operation "truncated to 32
      *> significant digits" (§2002:8.8.1.3.2, §2002:8.8.1.3.4), so the
      *> argument rules are tested against that value, and a violation sets
      *> EC-ARGUMENT-FUNCTION (§2002:15.2 AR13 "If the evaluation of an
      *> argument results in an incorrect value for that argument according
      *> to the rules specified in the function definition"). Every leg is
      *> one where the exact value and the 32-digit value land on opposite
      *> sides of a rule. B = 10 ** 30 (PIC 9(31)), K = 3:
      *>   Z = B * 100 + 9 - B * 100: 10 ** 32 + 9 has 33 digits and is cut
      *>       to 10 ** 32, so Z is 0 (exactly 9).
      *>   D = (1 / K * K - 1) * 10 ** 30: 1 / K * K is 32 nines after the
      *>       point, less 1 is -1E-32, times 10 ** 30 is -0.01 (exactly 0).
      *> Legs (RAISED is the declarative; the rule each tests):
      *>   A1 FACTORIAL (3 + D), §2002:15.2 AR5 an integer: 2.99 - RAISED
      *>   A2 FACTORIAL (3 * K / K) = 6, 9 / 3 is exact: no exception
      *>   N1 ABS (Z - 1), AR9: 1 (exactly 8)
      *>   AN ANNUITY (Z - 1, 3), §2002:15.8.2 AR2 argument-1 >= 0: -1
      *>      - RAISED
      *>   ID INTEGER-OF-DAY (2000001 + D), §2002:15.37.2 AR1 an integer:
      *>      2000000.99 - RAISED
      *>   LG LOG (1 - 1 / K * K), §2002:15.43.2 AR2 greater than zero: the
      *>      argument is 1E-32 (exactly 0), so no exception; its value is
      *>      -73.68..., between -74 and -73
      *>   MX MAX (B * 100, B * 100 + 9) - B * 100, §2002:15.47.3 RV2: the
      *>      two arguments are equal (all 32 digits, situation 1's
      *>      exception), the leftmost is returned: 0 (exactly 9)
      *>   MN MIN (B * 100 + 9, B * 100) - B * 100, §2002:15.51.3 RV2: 0
      *>   MD MOD (7, Z), §2002:15.52.2 AR2 argument-2 not zero: RAISED
      *>   Y1 YEAR-TO-YYYY (Z - 1, 50, 2000), §2002:15.81.2 AR1: RAISED
      *>   Y2 YEAR-TO-YYYY (5, 50 + D, 2000), AR2 an integer: RAISED
      *>   Y3 YEAR-TO-YYYY (5, 50, 2000 + D), AR4 an integer: RAISED
      *>   Y4 YEAR-TO-YYYY (5, 50, 1650 - 9 + Z), AR6 the sum of argument-2
      *>      and argument-3 above 1699: 1691 - RAISED (exactly 1700)
      *>   Y5 YEAR-TO-YYYY (10, 50, 1955 + Z * 5), §2002:15.81.3 RV2:
      *>      maximum-year 2005, MOD (2005, 100) = 5 < 10, so
      *>      10 + 100 * (INTEGER (20.05) - 1) = 1910 (exactly 2010)
      *>   SC STANDARD-COMPARE ("A", "B", OT1, Z), §2002:15.69.2 AR5
      *>      argument-4 a positive nonzero integer: 0 - RAISED
      *>   IB INTEGER-OF-BOOLEAN of 110 one bits, §2002:15.35.3 RV1: the
      *>      unsigned value 2 ** 110 - 1 = 1298074214633706907132624082305023
      *>      (34 digits) is returned in a standard intermediate data item
      *>      (§2002:15.3.1), so it is cut to 32 digits; less
      *>      1298074214633706907132624082305 * 1000 it is 0 (exactly 23)
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5575AR.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT1 IS "ISO 14651_2020_TABLE1".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9(31) VALUE 1000000000000000000000000000000.
       01 K PIC 9 VALUE 3.
       01 V PIC S9(9).
       01 W PIC S9(3)V9(6).
       01 SC PIC X.
       01 BB PIC 1(110) VALUE ALL B"1".
       01 C PIC 9(31) VALUE 1298074214633706907132624082305.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "A1"
           COMPUTE V = FUNCTION FACTORIAL
               (3 + (1 / K * K - 1) * 10 ** 30)
           COMPUTE V = FUNCTION FACTORIAL (3 * K / K)
           IF V = 6 DISPLAY "A2 OK" ELSE DISPLAY "A2 BAD" END-IF
           COMPUTE V = FUNCTION ABS (B * 100 + 9 - B * 100 - 1)
           IF V = 1 DISPLAY "N1 OK" ELSE DISPLAY "N1 BAD" END-IF
           DISPLAY "AN"
           COMPUTE W = FUNCTION ANNUITY (B * 100 + 9 - B * 100 - 1, 3)
           DISPLAY "ID"
           COMPUTE V = FUNCTION INTEGER-OF-DAY
               (2000001 + (1 / K * K - 1) * 10 ** 30)
           COMPUTE W = FUNCTION LOG (1 - 1 / K * K)
           IF W > -74 AND W < -73
               DISPLAY "LG OK" ELSE DISPLAY "LG BAD" END-IF
           COMPUTE V = FUNCTION MAX (B * 100, B * 100 + 9) - B * 100
           IF V = 0 DISPLAY "MX OK" ELSE DISPLAY "MX BAD" END-IF
           COMPUTE V = FUNCTION MIN (B * 100 + 9, B * 100) - B * 100
           IF V = 0 DISPLAY "MN OK" ELSE DISPLAY "MN BAD" END-IF
           DISPLAY "MD"
           COMPUTE V = FUNCTION MOD (7, B * 100 + 9 - B * 100)
           DISPLAY "Y1"
           COMPUTE V = FUNCTION YEAR-TO-YYYY
               (B * 100 + 9 - B * 100 - 1, 50, 2000)
           DISPLAY "Y2"
           COMPUTE V = FUNCTION YEAR-TO-YYYY
               (5, 50 + (1 / K * K - 1) * 10 ** 30, 2000)
           DISPLAY "Y3"
           COMPUTE V = FUNCTION YEAR-TO-YYYY
               (5, 50, 2000 + (1 / K * K - 1) * 10 ** 30)
           DISPLAY "Y4"
           COMPUTE V = FUNCTION YEAR-TO-YYYY
               (5, 50, 1650 - 9 + (B * 100 + 9 - B * 100))
           COMPUTE V = FUNCTION YEAR-TO-YYYY
               (10, 50, 1955 + (B * 100 + 9 - B * 100) * 5)
           IF V = 1910 DISPLAY "Y5 OK" ELSE DISPLAY "Y5 BAD" END-IF
           DISPLAY "SC"
           MOVE FUNCTION STANDARD-COMPARE ("A", "B",
               OT1, B * 100 + 9 - B * 100) TO SC
           COMPUTE V = FUNCTION INTEGER-OF-BOOLEAN (BB) - C * 1000
           IF V = 0 DISPLAY "IB OK" ELSE DISPLAY "IB BAD" END-IF
           DISPLAY "DONE"
           STOP RUN.
