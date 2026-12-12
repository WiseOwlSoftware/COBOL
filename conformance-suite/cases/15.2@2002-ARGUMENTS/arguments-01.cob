      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-arg-alphabetic-alphanumeric
      *> rules: [2002-AR-15.2-1, 2002-AR-15.2-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.2 AR1 - an alphabetic argument: an elementary data
      *> item of class alphabetic, or an alphanumeric literal of only
      *> alphabetic characters, given to functions Table 22 marks Alph
      *> (UPPER-CASE, LENGTH, REVERSE, MAX, ORD-MAX, ORD-MIN).
      *> §2002:15.2 AR2 - an alphanumeric argument: a data item of class
      *> alphabetic or alphanumeric or an alphanumeric literal; a
      *> strongly-typed group item is treated as class and category
      *> alphanumeric (LOWER-CASE, LENGTH, UPPER-CASE, REVERSE of ST1).
      *> Expected lines, each from the 2002 function definitions:
      *>   AL1 HELLO   §2002:15.78.3 RV1, "hello" upper-cased.
      *>   AL2 05 03   §2002:15.39.3 RV3, alphanumeric positions of
      *>               PIC A(5) and of the literal "abc".
      *>   AL3 cba     §2002:15.65.3 RV1, position j takes n-j+1.
      *>   AL4 olleh   REVERSE of the PIC A item itself.
      *>   AL5 WORLD   §2002:15.47.3 RV1, a single argument-1 is the
      *>               greatest.
      *>   AL6 3 OK    ORD-MAX and ORD-MIN of two DIFFERENT values name
      *>               the two positions (§2002:15.58.3 RV1, 15.59.3
      *>               RV1), so they sum to 3 whatever the collating
      *>               sequence; MAX is the argument ORD-MAX names.
      *>   AN1 abcd    §2002:15.45.3 RV1 on a PIC X item.
      *>   AN2 ab-1    LOWER-CASE of a literal that is not alphabetic.
      *>   AN3 03 ABC cBa  LENGTH, UPPER-CASE and REVERSE of the
      *>               strongly-typed group ST1 holding "aBc".
      *>   AN4 1 1     alphabetic and alphanumeric arguments mixed
      *>               (§2002:15.58.2 AR2); equal values, so the
      *>               leftmost is named (15.58.3 RV3).
      *> A refusal of any argument, or a wrong size, fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ARG01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-LOW   PIC A(5) VALUE "hello".
       01 A-ONE   PIC A(5) VALUE "WORLD".
       01 A-TWO   PIC A(5) VALUE "HELLO".
       01 X-AN    PIC X(4) VALUE "abCD".
       01 X-TWO   PIC X(5) VALUE "HELLO".
       01 ST-T TYPEDEF STRONG.
          05 STF  PIC X(3).
       01 ST1 TYPE ST-T.
       01 N2A     PIC 99.
       01 N2B     PIC 99.
       01 N1A     PIC 9.
       01 N1B     PIC 9.
       01 N1C     PIC 9.
       01 W5      PIC X(5).
       PROCEDURE DIVISION.
       P0.
           DISPLAY "AL1 " FUNCTION UPPER-CASE(A-LOW)
           MOVE FUNCTION LENGTH(A-LOW) TO N2A
           MOVE FUNCTION LENGTH("abc") TO N2B
           DISPLAY "AL2 " N2A " " N2B
           DISPLAY "AL3 " FUNCTION REVERSE("abc")
           DISPLAY "AL4 " FUNCTION REVERSE(A-LOW)
           DISPLAY "AL5 " FUNCTION MAX(A-ONE)
           MOVE FUNCTION ORD-MAX(A-ONE A-TWO) TO N1A
           MOVE FUNCTION ORD-MIN(A-ONE A-TWO) TO N1B
           COMPUTE N1C = N1A + N1B
           MOVE FUNCTION MAX(A-ONE A-TWO) TO W5
           IF (N1A = 1 AND W5 = A-ONE) OR (N1A = 2 AND W5 = A-TWO)
               DISPLAY "AL6 " N1C " OK"
           ELSE
               DISPLAY "AL6 " N1C " BAD " W5
           END-IF
           DISPLAY "AN1 " FUNCTION LOWER-CASE(X-AN)
           DISPLAY "AN2 " FUNCTION LOWER-CASE("AB-1")
           MOVE "aBc" TO STF OF ST1
           MOVE FUNCTION LENGTH(ST1) TO N2A
           DISPLAY "AN3 " N2A " " FUNCTION UPPER-CASE(ST1) " "
                   FUNCTION REVERSE(ST1)
           MOVE FUNCTION ORD-MAX(A-TWO X-TWO) TO N1A
           MOVE FUNCTION ORD-MIN(X-TWO A-TWO) TO N1B
           DISPLAY "AN4 " N1A " " N1B
           GOBACK.
       END PROGRAM G2ARG01.
      *>--- test
      *> id: g2-arg-object
      *> rules: [2002-AR-15.2-10]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.2 AR10 - "An object reference shall be specified; the
      *> predefined object reference SUPER shall not be specified":
      *> object references given to LENGTH and BYTE-LENGTH, the two
      *> functions §2002:15.5 Table 22 marks Obj1. The SUPER arm is the
      *> refusal g2-arg-super-refused beside this case.
      *> Expected lines; the size of an object reference is the
      *> implementor's, so the case pins what the text fixes:
      *>   OB1 OK  LENGTH (§2002:15.39.3 RV3) and BYTE-LENGTH
      *>           (§2002:15.12.3 RV1) of a USAGE OBJECT REFERENCE item
      *>           are its size, so positive.
      *>   OB2 OK  two items of the same description have one size.
      *>   OB3 OK  the predefined object reference SELF, in a method of
      *>           the class, is an object reference argument too.
      *> A refused argument fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ARG05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2ARG5K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE.
       01 O2 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       P0.
           IF FUNCTION LENGTH(O1) > 0
              AND FUNCTION BYTE-LENGTH(O1) > 0
               DISPLAY "OB1 OK"
           ELSE
               DISPLAY "OB1 BAD"
           END-IF
           IF FUNCTION LENGTH(O1) = FUNCTION LENGTH(O2)
              AND FUNCTION BYTE-LENGTH(O1) = FUNCTION BYTE-LENGTH(O2)
               DISPLAY "OB2 OK"
           ELSE
               DISPLAY "OB2 BAD"
           END-IF
           INVOKE G2ARG5K "NEW" RETURNING O1
           INVOKE O1 "M1"
           GOBACK.
       END PROGRAM G2ARG05.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2ARG5K INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           IF FUNCTION LENGTH(SELF) > 0
              AND FUNCTION BYTE-LENGTH(SELF) > 0
               DISPLAY "OB3 OK"
           ELSE
               DISPLAY "OB3 BAD"
           END-IF.
       END METHOD M1.
       END OBJECT.
       END CLASS G2ARG5K.
      *>--- test
      *> id: g2-arg-super-refused
      *> rules: [2002-AR-15.2-10]
      *> portable: unverified
      *>---
      *> §2002:15.2 AR10 - "the predefined object reference SUPER shall
      *> not be specified" as an object argument; §2002:8.4.2.8.2 SR3
      *> limits SUPER to the object of an object-property identifier or
      *> of a method invocation. FUNCTION LENGTH(SUPER) in method M1 is
      *> therefore refused at 2002. The accepted arm (an object
      *> reference and SELF as arguments) is g2-arg-object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ARG06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2ARG6K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       P0.
           INVOKE G2ARG6K "NEW" RETURNING O1
           INVOKE O1 "M1"
           STOP RUN.
       END PROGRAM G2ARG06.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2ARG6K INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION LENGTH(SUPER)
           DISPLAY R.
       END METHOD M1.
       END OBJECT.
       END CLASS G2ARG6K.
      *>--- test
      *> id: g2-arg-boolean
      *> rules: [2002-AR-15.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.2 AR3 - a boolean argument is "A bit group item, a
      *> boolean expression or literal, or an elementary boolean data
      *> item"; each of the four forms is given to INTEGER-OF-BOOLEAN
      *> and LENGTH (Table 22 Bool1).
      *> INTEGER-OF-BOOLEAN is the unsigned binary value of the bit
      *> configuration (§2002:15.35.3 RV1); LENGTH of a bit group item,
      *> an elementary boolean item or a boolean literal is its count of
      *> boolean positions (§2002:15.39.3 RV1). The expressions use the
      *> 2002 operators of §2002:8.8.2: B-NOT before B-AND before B-XOR
      *> before B-OR, and a shorter operand extended on the right with
      *> boolean zeros (8.8.2 rule 7).
      *>   BO1 010  item B"1010".
      *>   BO2 005  literal B"101".
      *>   BO3 002  1010 B-AND 0110 = 0010.
      *>   BO4 014  1010 B-OR 0110 = 1110.
      *>   BO5 012  1010 B-XOR 0110 = 1100.
      *>   BO6 005  B-NOT 1010 = 0101.
      *>   BO7 012  (1010 B-OR 0110) B-AND 1100 = 1100.
      *>   BO8 008  1010 B-AND 11 -> 1010 B-AND 1100 = 1000.
      *>   BO9 008 241  the bit group BG (1111 then 0001): 8 boolean
      *>               positions, 11110001 = 241.
      *>   BO10 004 003 LENGTH of the item and of the literal.
      *> A refused argument form, or a wrong value, fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ARG02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-BOOL       PIC 1(4) VALUE B"1010".
       01 B-BOOL2      PIC 1(4) VALUE B"0110".
       01 BG GROUP-USAGE BIT.
          05 BG1 PIC 1(4) VALUE B"1111".
          05 BG2 PIC 1(4) VALUE B"0001".
       01 N3A          PIC 999.
       01 N3B          PIC 999.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION INTEGER-OF-BOOLEAN(B-BOOL) TO N3A
           DISPLAY "BO1 " N3A
           MOVE FUNCTION INTEGER-OF-BOOLEAN(B"101") TO N3A
           DISPLAY "BO2 " N3A
           MOVE FUNCTION INTEGER-OF-BOOLEAN(B-BOOL B-AND B-BOOL2)
             TO N3A
           DISPLAY "BO3 " N3A
           MOVE FUNCTION INTEGER-OF-BOOLEAN(B-BOOL B-OR B-BOOL2)
             TO N3A
           DISPLAY "BO4 " N3A
           MOVE FUNCTION INTEGER-OF-BOOLEAN(B-BOOL B-XOR B-BOOL2)
             TO N3A
           DISPLAY "BO5 " N3A
           MOVE FUNCTION INTEGER-OF-BOOLEAN(B-NOT B-BOOL) TO N3A
           DISPLAY "BO6 " N3A
           MOVE FUNCTION INTEGER-OF-BOOLEAN(
                (B-BOOL B-OR B-BOOL2) B-AND B"1100") TO N3A
           DISPLAY "BO7 " N3A
           MOVE FUNCTION INTEGER-OF-BOOLEAN(B-BOOL B-AND B"11")
             TO N3A
           DISPLAY "BO8 " N3A
           MOVE FUNCTION LENGTH(BG) TO N3A
           MOVE FUNCTION INTEGER-OF-BOOLEAN(BG) TO N3B
           DISPLAY "BO9 " N3A " " N3B
           MOVE FUNCTION LENGTH(B-BOOL) TO N3A
           MOVE FUNCTION LENGTH(B"101") TO N3B
           DISPLAY "BO10 " N3A " " N3B
           GOBACK.
       END PROGRAM G2ARG02.
      *>--- test
      *> id: g2-arg-index-pointer
      *> rules: [2002-AR-15.2-4, 2002-AR-15.2-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.2 AR4 - "An index data item shall be specified": index
      *> data items given to MAX, MIN, ORD-MAX, ORD-MIN, LENGTH and
      *> BYTE-LENGTH (Table 22 Ind1).
      *> §2002:15.2 AR12 - "A data item of class pointer shall be
      *> specified": a USAGE POINTER item given to LENGTH and
      *> BYTE-LENGTH (Table 22 Ptr1).
      *> The implementor chooses the value an index data item holds for
      *> an occurrence number (§2002:13.16.58.3 GR9), and index data
      *> items compare by those actual values (§2002:8.8.4.1.1.10), so
      *> the expectations rest only on what the text fixes:
      *>   IX1 3 OK  IX1 (occurrence 3) and IX2 (occurrence 5) differ,
      *>             so ORD-MAX and ORD-MIN name the two positions and
      *>             sum to 3 (§2002:15.58.3 RV1, 15.59.3 RV1); MAX and
      *>             MIN return the content of the argument they name
      *>             (§2002:15.47.3 RV1), and SET TX TO that content
      *>             then SET W-N TO TX gives its occurrence number.
      *>   IX2 1 1 03  IX3 was SET from IX1 (content placed unchanged),
      *>             so the two are equal and ORD-MAX and ORD-MIN name
      *>             the leftmost (15.58.3 RV3); MAX(IX3) is
      *>             occurrence 3.
      *>   IX3 OK    LENGTH and BYTE-LENGTH of an index data item are
      *>             the size of a data item, so positive (15.39.3 RV3,
      *>             15.12.3 RV1); the size itself is the implementor's.
      *>   PT1 OK    the same for the pointer item P1.
      *> A refused argument, or a wrong ordinal, fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ARG03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 TE PIC X OCCURS 9 INDEXED BY TX.
       01 IX1 USAGE INDEX.
       01 IX2 USAGE INDEX.
       01 IX3 USAGE INDEX.
       01 P1  USAGE POINTER.
       01 W-MX PIC 99.
       01 W-MN PIC 99.
       01 N1A  PIC 9.
       01 N1B  PIC 9.
       01 N1C  PIC 9.
       PROCEDURE DIVISION.
       P0.
           SET TX TO 3
           SET IX1 TO TX
           SET TX TO 5
           SET IX2 TO TX
           SET IX3 TO IX1
           MOVE FUNCTION ORD-MAX(IX1 IX2) TO N1A
           MOVE FUNCTION ORD-MIN(IX1 IX2) TO N1B
           COMPUTE N1C = N1A + N1B
           SET TX TO FUNCTION MAX(IX1 IX2)
           SET W-MX TO TX
           SET TX TO FUNCTION MIN(IX1 IX2)
           SET W-MN TO TX
           IF ((N1A = 1 AND W-MX = 3) OR (N1A = 2 AND W-MX = 5))
              AND ((N1B = 1 AND W-MN = 3) OR (N1B = 2 AND W-MN = 5))
               DISPLAY "IX1 " N1C " OK"
           ELSE
               DISPLAY "IX1 " N1C " BAD " W-MX " " W-MN
           END-IF
           MOVE FUNCTION ORD-MAX(IX1 IX3) TO N1A
           MOVE FUNCTION ORD-MIN(IX1 IX3) TO N1B
           SET TX TO FUNCTION MAX(IX3)
           SET W-MX TO TX
           DISPLAY "IX2 " N1A " " N1B " " W-MX
           IF FUNCTION LENGTH(IX1) > 0
              AND FUNCTION BYTE-LENGTH(IX1) > 0
               DISPLAY "IX3 OK"
           ELSE
               DISPLAY "IX3 BAD"
           END-IF
           IF FUNCTION LENGTH(P1) > 0
              AND FUNCTION BYTE-LENGTH(P1) > 0
               DISPLAY "PT1 OK"
           ELSE
               DISPLAY "PT1 BAD"
           END-IF
           GOBACK.
       END PROGRAM G2ARG03.
      *>--- test
      *> id: pb5575-std-arith-argument-rules
      *> rules: [2002-AR-15.2-5, 2002-AR-15.2-9, 2002-AR-15.8.2-2, 2002-AR-15.37.2-1, 2002-AR-15.43.2-2, 2002-RV-15.47.3-2, 2002-RV-15.51.3-2, 2002-AR-15.52.2-2, 2002-AR-15.81.2-1, 2002-AR-15.81.2-2, 2002-AR-15.81.2-4, 2002-AR-15.81.2-6, 2002-RV-15.81.3-2, 2002-AR-15.69.2-5, 2002-RV-15.35.3-1]
      *> accept: [2002]
      *>---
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
           GOBACK.
       END PROGRAM PB5575AR.
      *>--- test
      *> id: g2-arg-keyword-locale
      *> rules: [2002-AR-15.2-6, 2002-AR-15.2-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:15.2 AR6 - "A keyword shall be specified in accordance
      *> with the function definition": the 2002 keyword arguments are
      *> ANYCASE and LOCALE of NUMVAL-C and TEST-NUMVAL-C (Table 22
      *> Key2/Key3; §2002:15.55.1, §2002:15.76.1).
      *> §2002:15.2 AR7 - "A locale-name defined in the SPECIAL-NAMES
      *> paragraph shall be specified": LOC1 of the LOCALE clause given
      *> to LOCALE-COMPARE, NUMVAL-C and TEST-NUMVAL-C.
      *> Expected lines, each from the 2002 function definitions; the
      *> locale legs use only content every LC_MONETARY and every
      *> cultural ordering treat alike:
      *>   KW1 1234.50  ANYCASE makes "USD" match "usd" (§2002:15.55.2
      *>                AR3); the value is 1234.50 (15.55.3 RV1).
      *>   KW2 00 01    TEST-NUMVAL-C: 0 when argument-1 conforms; with
      *>                no ANYCASE the case-sensitive "USD" does not
      *>                match, so the first character is in error
      *>                (§2002:15.76.3 RV1).
      *>   KW3 1234.00 1234.00  NUMVAL-C of a digits-only string with
      *>                LOCALE LOC1 and with a bare LOCALE.
      *>   KW4 00       TEST-NUMVAL-C of the same with LOCALE LOC1.
      *>   LC1 = =      LOCALE-COMPARE with LOC1: trailing spaces are
      *>                truncated (§2002:15.40.3 RV2), the operands are
      *>                then the same, so '=' (15.40.3 RV5).
      *> A refused keyword or locale-name, or a wrong value, fails it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ARG04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LOC1 IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-ABC   PIC X(5) VALUE "abc".
       01 E-A     PIC 9(4).99.
       01 E-B     PIC 9(4).99.
       01 N2A     PIC 99.
       01 N2B     PIC 99.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION NUMVAL-C("usd1,234.50" "USD" ANYCASE) TO E-A
           DISPLAY "KW1 " E-A
           MOVE FUNCTION TEST-NUMVAL-C("usd12.5" "USD" ANYCASE) TO N2A
           MOVE FUNCTION TEST-NUMVAL-C("usd12.5" "USD") TO N2B
           DISPLAY "KW2 " N2A " " N2B
           MOVE FUNCTION NUMVAL-C("1234" LOCALE LOC1) TO E-A
           MOVE FUNCTION NUMVAL-C("1234" LOCALE) TO E-B
           DISPLAY "KW3 " E-A " " E-B
           MOVE FUNCTION TEST-NUMVAL-C("1234" LOCALE LOC1) TO N2A
           DISPLAY "KW4 " N2A
           DISPLAY "LC1 " FUNCTION LOCALE-COMPARE("abc" "abc  " LOC1)
                   " " FUNCTION LOCALE-COMPARE(X-ABC "abc" LOC1)
           GOBACK.
       END PROGRAM G2ARG04.
