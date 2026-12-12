*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3952_numval_f_exponent_sign_required
*> rules: [AR-15.69.3-1, RV-15.95.4-1, DOC-A.1-90]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3952 - ISO 15.69.3 rule 1: the exponent of a NUMVAL-F argument is `E [space-string] {+|-}
      *> [space-string] n`, the sign in BRACES (a required choice, verified on printed page 898), unlike the
      *> optional leading sign. "1.5E2" is therefore NOT a conforming argument. GnuCOBOL's NUMVAL-F is lenient
      *> and reads it as 150; that is not the standard (15.69.3 r1), and WiseOwl COBOL follows the standard
      *> here, because the two functions must agree: 15.95.1 says TEST-NUMVAL-F "verifies that the contents of
      *> argument-1 conform to the specification for argument-1 of the NUMVAL-F function", and its 15.95.4 r1
      *> names the first character in error - the digit where the sign belongs (position 5 of "1.5E2", position
      *> 3 of "1E2"). A NUMVAL-F reference with that argument sets EC-ARGUMENT-FUNCTION (15.3 r14), checking is
      *> off here, and the implementor defines the result: DOC-A.1-90's zero value of the numeric type, 0.
      *> Each leg can fail alone: R1/R2/R3 read 150, 150 and 100 if the scan admitted an unsigned exponent (the
      *> GnuCOBOL reading); T1/T2/T3 read 000 if TEST-NUMVAL-F admitted it; C1/C2 are the signed controls
      *> that must keep their values (+150 and +0.015) with a TEST-NUMVAL-F of 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3952NVFEXP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 PIC X(8) VALUE "1.5E2".
       01 A2 PIC X(8) VALUE "1.5e2".
       01 A3 PIC X(8) VALUE "1E2".
       01 A4 PIC X(8) VALUE "1.5E+2".
       01 A5 PIC X(8) VALUE "1.5e-2".
       01 R  PIC S9(5)V9(3) SIGN LEADING SEPARATE.
       01 T  PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION NUMVAL-F(A1)
           DISPLAY "R1=" R
           COMPUTE T = FUNCTION TEST-NUMVAL-F(A1)
           DISPLAY "T1=" T
           COMPUTE R = FUNCTION NUMVAL-F(A2)
           DISPLAY "R2=" R
           COMPUTE T = FUNCTION TEST-NUMVAL-F(A2)
           DISPLAY "T2=" T
           COMPUTE R = FUNCTION NUMVAL-F(A3)
           DISPLAY "R3=" R
           COMPUTE T = FUNCTION TEST-NUMVAL-F(A3)
           DISPLAY "T3=" T
           COMPUTE R = FUNCTION NUMVAL-F(A4)
           DISPLAY "C1=" R
           COMPUTE T = FUNCTION TEST-NUMVAL-F(A4)
           DISPLAY "U1=" T
           COMPUTE R = FUNCTION NUMVAL-F(A5)
           DISPLAY "C2=" R
           COMPUTE T = FUNCTION TEST-NUMVAL-F(A5)
           DISPLAY "U2=" T
           GOBACK.
       END PROGRAM PB3952NVFEXP.
*>--- test
*> id: numvalf_decimal_comma_and_spaces
*> rules: [AR-15.69.3-4, AR-15.69.3-5, RV-15.69.4-1, FMT-15.69.2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:15.69 NUMVAL-F — two argument-side rules that need DISTINCT source units:
      *> NUMVALFSPC (no DECIMAL-POINT IS COMMA) pins §2023:15.69.4 RV1 — "Leading, trailing, and embedded
      *> spaces are ignored" — with every space sitting in a slot the §2023:15.69.3 AR1 format licenses
      *> (after the sign, after E, around the exponent sign and n): " + 1.5E + 1 " is +1.5×10¹ = 15.
      *> ⚠ The exponent SIGN is REQUIRED: the §2023:15.69.3 AR1 format (verified on printed page 898) puts
      *> the exponent's +/− in BRACES (a required choice), unlike the OPTIONAL square-bracket leading
      *> sign — "2.5E2" is not a legal argument, so every exponent below is written signed.
      *> DPCPROG (DECIMAL-POINT IS COMMA) pins §2023:15.69.3 AR4 — "the character comma shall be used in
      *> argument-1 instead of the character period to represent the decimal separator" — so "1,5E+1"
      *> is 15 and "2,25E+2" is 225. Integer receivers keep the output free of separator editing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALFSPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R3  PIC 999.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION NUMVAL-F(" + 1.5E + 1 ") TO R3
           DISPLAY "S1=" R3
           MOVE FUNCTION NUMVAL-F("  2.5E+2  ") TO R3
           DISPLAY "S2=" R3
           CALL "DPCPROG"
           GOBACK.
       END PROGRAM NUMVALFSPC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DPCPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R3  PIC 999.
       PROCEDURE DIVISION.
       DP.
           MOVE FUNCTION NUMVAL-F("1,5E+1") TO R3
           DISPLAY "D1=" R3
           MOVE FUNCTION NUMVAL-F("2,25E+2") TO R3
           DISPLAY "D2=" R3
           GOBACK.
       END PROGRAM DPCPROG.
