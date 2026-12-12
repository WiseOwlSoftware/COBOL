*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1143_native_product_beyond_scaled_int128
*> rules: [GR-14.9.26.4-1, GR-14.9.26.4-2, GR-14.9.26.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1143 (rows GR-14.9.26.4-1, -2, -4) - 14.9.26.4 GR1/GR2: "The product of the multiplier and
      *>   the multiplicand is stored as the new value".  14.7.7 r2 a) limits the COMPOSITE of operands (their
      *>   superimposition aligned on the decimal point) to 31 digits - not the product of their UNSCALED
      *>   values: PIC 9V9(30) times PIC 9V9(30) is a legal statement (composite 1 + 30 = 31 digits) whose
      *>   unscaled operands are 31 digits each and whose scaled product is 61 digits.  The emitter multiplied
      *>   the two scaled values unchecked, so the product wrapped modulo 2**128 and a wrong value was stored
      *>   with no condition (measured: 1.5 * 2.25 stored 7.3...).  The exact products below:
      *>   - 1.5 * 2.25 = 3.375;  1.5 * 0.5 = 0.75;  (1.5 * 2.25) + 0.5 = 3.875;
      *>   - 9.5 * 9.5 = 90.25, which a PIC 9V9(29) receiver (ONE integer digit) cannot hold: a REAL size
      *>     error, taken through ON SIZE ERROR with the receiver unchanged (14.7.5 rule 1 / case 3) - the
      *>     control that proves the fix did not just stop raising;
      *>   - the DIVIDE sibling: the radix alignment of the dividend multiplies it by 10**exp, exp =
      *>     divisor scale + receiver scale - dividend scale = 20 + 10 - 0 = 30, so 1234567890 * 10**30 is
      *>     1.2e39 - past the carrier - while the quotient 1234567890 / 3.0 = 411522630 is tiny.
      *>   cite.py --check 14.9.26.4 "The product of the multiplier and the multiplicand is stored as the
      *>     new value of the data item referenced by identifier-2" -> OK 14.9.26.4 1)
      *>   cite.py --check 14.7.7 "the composite of operands shall not contain more than 31 digits"
      *>     -> OK 14.7.7 2) a)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1143PRD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC 9V9(30) VALUE 1.5.
       01 B  PIC 9V9(30) VALUE 0.5.
       01 C  PIC 9V9(30) VALUE 2.25.
       01 X  PIC 9V9(30) VALUE 9.5.
       01 R  PIC 9V9(29).
       01 E  PIC 9.9(5).
       01 D1 PIC 9(10) VALUE 1234567890.
       01 D2 PIC 9V9(20) VALUE 3.0.
       01 Q  PIC 9(10)V9(10).
       01 EQ PIC 9(10).9(2).
       01 A1 PIC S9V9(30) VALUE 1.000000000000000000000000000001.
       01 B1 PIC S9V9(30) VALUE 1.000000000000000000000000000001.
       01 N1 PIC S9V9(30) VALUE -1.000000000000000000000000000001.
       01 R30 PIC S9V9(30) VALUE 7.
       01 E30 PIC +9.9(30).
       PROCEDURE DIVISION.
       MAIN.
           MULTIPLY A BY C GIVING R
           MOVE R TO E
           DISPLAY "GIVING=" E
           COMPUTE R = A * C
           MOVE R TO E
           DISPLAY "COMPUTE=" E
           MULTIPLY A BY B
           MOVE B TO E
           DISPLAY "FORMAT-1=" E
           COMPUTE R = (A * C) + 0.5
           MOVE R TO E
           DISPLAY "NESTED=" E
           MULTIPLY A BY C GIVING R
               ON SIZE ERROR DISPLAY "SIZE-ERROR-UNEXPECTED"
               NOT ON SIZE ERROR
                   MOVE R TO E
                   DISPLAY "NO-SIZE-ERROR=" E
           END-MULTIPLY
           MOVE 1 TO R
           MULTIPLY X BY X GIVING R
               ON SIZE ERROR DISPLAY "SIZE-ERROR-95-TIMES-95"
               NOT ON SIZE ERROR DISPLAY "SIZE-ERROR-MISSED"
           END-MULTIPLY
           MOVE R TO E
           DISPLAY "RECEIVER-UNCHANGED=" E
           DIVIDE D1 BY D2 GIVING Q
           MOVE Q TO EQ
           DISPLAY "DIVIDE=" EQ
           COMPUTE Q = D1 / D2
           MOVE Q TO EQ
           DISPLAY "COMPUTE-DIVIDE=" EQ
      *> THE ROUNDED MODES SEE A TAIL PAST THE 34 DIGITS THE SDIDI KEEPS.  A1 x B1 is exactly
      *> 1 + 2e-30 + 1e-60 (61 digits).  Stored at scale 30 (14.7.4.3): no ROUNDED phrase is
      *> TRUNCATION, ...002; NEAREST-EVEN and NEAREST-AWAY-FROM-ZERO see a tail far below half,
      *> ...002; AWAY-FROM-ZERO and TOWARD-GREATER of a POSITIVE value go up on any nonzero
      *> tail, ...003.  For the NEGATIVE product (-1.000...001 x 1.000...001 = -(1 + 2e-30 +
      *> 1e-60)) AWAY-FROM-ZERO and TOWARD-LESSER give -...003 and TOWARD-GREATER gives -...002.
      *> A truncation to 34 digits would have hidden the 1e-60.  Expected values: exact product
      *> rounded once (Python fractions).
           COMPUTE R30 = A1 * B1
           MOVE R30 TO E30
           DISPLAY "TRUNCATION=" E30
           COMPUTE R30 ROUNDED MODE IS NEAREST-EVEN = A1 * B1
           MOVE R30 TO E30
           DISPLAY "NEAREST-EVEN=" E30
           COMPUTE R30 ROUNDED MODE IS AWAY-FROM-ZERO = A1 * B1
           MOVE R30 TO E30
           DISPLAY "AWAY-FROM-ZERO=" E30
           COMPUTE R30 ROUNDED MODE IS TOWARD-GREATER = A1 * B1
           MOVE R30 TO E30
           DISPLAY "TOWARD-GREATER=" E30
           COMPUTE R30 ROUNDED MODE IS AWAY-FROM-ZERO = N1 * B1
           MOVE R30 TO E30
           DISPLAY "NEGATIVE-AWAY=" E30
           COMPUTE R30 ROUNDED MODE IS TOWARD-GREATER = N1 * B1
           MOVE R30 TO E30
           DISPLAY "NEGATIVE-TOWARD-GREATER=" E30
      *> PROHIBITED (14.7.4.3 r7): the exact product cannot be represented at scale 30, so the
      *> size error condition exists and the receiver is unchanged.
           MOVE 1 TO R30
           MULTIPLY A1 BY B1 GIVING R30 ROUNDED MODE IS PROHIBITED
               ON SIZE ERROR DISPLAY "SIZE-ERROR-PROHIBITED"
               NOT ON SIZE ERROR DISPLAY "PROHIBITED-MISSED"
           END-MULTIPLY
           MOVE R30 TO E30
           DISPLAY "PROHIBITED-UNCHANGED=" E30
           GOBACK.
END PROGRAM PB1143PRD.
*>--- test
*> id: pb134_giving_sending_operands
*> rules: [GR-14.9.26.4-2, GR-14.9.44.4-2, FMT-14.9.2.2, FMT-14.9.12.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB134 - the GIVING forms' SENDING operands (ISO 14.9.2.2 / 14.9.44.2 / 14.9.26.2 /
      *> 14.9.12.2 Format 2: `TO/FROM/BY/INTO {identifier-2 | literal-2}` - a literal or a
      *> function-identifier per 8.4.3.1.2 - where the old grammar demanded receivers and parse-errored).
      *> Derived: C = 1+2 = 3; D = 1 + SQRT(9) = 4 (the first fix attempt bound the function's ARGUMENT
      *> and computed 10 - the PB45 walk trap, re-sprung and re-pinned here); Q = 10/2 = 5; S = 5-1 = 4;
      *> M = 3*4 = 12.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C PIC 9(4).
       01 D PIC 9(4).
       01 N PIC 9(4) VALUE 9.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO 2 GIVING C
           DISPLAY "C=" C
           ADD 1 TO FUNCTION SQRT(N) GIVING D
           DISPLAY "D=" D
           DIVIDE 2 INTO 10 GIVING C
           DISPLAY "Q=" C
           SUBTRACT 1 FROM 5 GIVING C
           DISPLAY "S=" C
           MULTIPLY 3 BY 4 GIVING C
           DISPLAY "M=" C
           GOBACK.
END PROGRAM AR1.
*>--- test
*> id: pb1142_arithmetic_identifier_operands
*> rules: [SR-14.9.26.3-1, FMT-14.9.26.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1142 - the arithmetic verbs' operands over every identifier format the grammar writes:
      *> a data reference, a function-identifier (ISO 8.4.3.1.2 Format 1) and
      *> an inline method invocation (Format 4, introduced by COBOL 2002 - hence this edition).
      *> The receiver screen of the arithmetic verbs' first format and the
      *> 8.8.1.1 class screen are the negatives' business; this pins that every LEGAL arm still binds and
      *> computes. Every expected value is DERIVED from the standard, not captured:
      *>   1 MULTIPLY F2  14.9.26.4 GR2: A (2.5) x GETX (4.0) = 10.0 stored in C (PIC 9(3)V9) -> 0100.
      *>   2 ADD F2       14.9.2.4 GR2: A + GETX = 2.5 + 4.0 = 6.5 -> 0065.
      *>   3 SUBTRACT F2  14.9.44.4 GR2: GETX - A = 4.0 - 2.5 = 1.5 -> 0015.
      *>   4 DIVIDE F2    14.9.12.4 GR2 a): GETX / A = 4.0 / 2.5 = 1.6 -> 0016.
      *>   5 MULTIPLY F1  identifier-1 an inline invocation: B (3.3) x 4.0 = 13.2 -> 0132.
      *>   6 ADD F1       identifier-1 a numeric function (15.44.1: INTEGER(4.5) = 4, "the greatest
      *>                  integer value that is less than or equal to the argument"): B + 4 = 13.2 + 4
      *>                  = 17.2 -> 0172.
      *>   7 DIVIDE F1    two DATA receivers, identifier-1 a numeric function (INTEGER(2.9) = 2):
      *>                  B 17.2 / 2 = 8.6 -> 0086; C 1.6 / 2 = 0.8 -> 0008.
      *>   8 EVALUATE     a SOLE alphanumeric inline invocation is a legal comparand (8.4.3.4.4 GR1: the
      *>                  temporary has the method's RETURNING class) - "12" = "12" -> YES.
      *>   9 relation     the same in an IF (8.8.4.2.1) -> YES.
      *>  10 COMPUTE      8.8.1.1: a NUMERIC inline invocation is an arithmetic operand: 4.0 x 2 = 8.0 -> 0080.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1142AO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1142AC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3)V9 VALUE 2.5.
       01 B PIC 9(3)V9 VALUE 3.3.
       01 C PIC 9(3)V9 VALUE 0.
       01 OB USAGE OBJECT REFERENCE PB1142AC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1142AC "NEW" RETURNING OB.
           MULTIPLY A BY OB :: "GETX" GIVING C.
           DISPLAY "1=" C.
           ADD A TO OB :: "GETX" GIVING C.
           DISPLAY "2=" C.
           SUBTRACT A FROM OB :: "GETX" GIVING C.
           DISPLAY "3=" C.
           DIVIDE A INTO OB :: "GETX" GIVING C.
           DISPLAY "4=" C.
           MULTIPLY OB :: "GETX" BY B.
           DISPLAY "5=" B.
           ADD FUNCTION INTEGER(4.5) TO B.
           DISPLAY "6=" B.
           DIVIDE FUNCTION INTEGER(2.9) INTO B C.
           DISPLAY "7=" B " " C.
           EVALUATE OB :: "GETNAME"
               WHEN "12" DISPLAY "8=YES"
               WHEN OTHER DISPLAY "8=NO"
           END-EVALUATE.
           IF OB :: "GETNAME" = "12"
               DISPLAY "9=YES"
           ELSE
               DISPLAY "9=NO"
           END-IF.
           COMPUTE C = OB :: "GETX" * 2.
           DISPLAY "10=" C.
           GOBACK.
       END PROGRAM PB1142AO.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1142AC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC 9(3)V9.
       PROCEDURE DIVISION RETURNING LK-X.
       MAIN.
           MOVE 4 TO LK-X.
       END METHOD GETX.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC X(2).
       PROCEDURE DIVISION RETURNING LK-N.
       MAIN.
           MOVE "12" TO LK-N.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB1142AC.
