*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb40-numeric-function-in-integer-position
*> rules: [SR-8.4.3.2.3-11]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR11: "A numeric function shall not be specified where an
      *> integer operand is required, EVEN THOUGH A PARTICULAR REFERENCE OF THE
      *> NUMERIC FUNCTION MIGHT YIELD AN INTEGER VALUE." 15.15.3 r1 makes CHAR's
      *> argument an integer, and 15.7.1's table makes FUNCTION ABS over a SCALED
      *> item a NUMERIC function, not an integer one.
      *>
      *> IT COMPILED CLEAN (fix-queue PB40). The 15.3 screen resolves through
      *> 8.5.2.1 Table 2's CLASS column, and 15.2 items 5 and 6 put BOTH integer
      *> and numeric functions in class numeric — so the 'i' code could not tell
      *> them apart and admitted both. 15.3 type 6 is INTEGER, and integer is not
      *> a class; that is why a class screen was structurally unable to enforce it.
      *>
      *> ⚠ SR11 decides on the function's TYPE, not on the value this reference
      *> would produce — which is what makes the rejection safe. The sibling
      *> shapes that must KEEP compiling (an integer literal, an integer item, an
      *> always-integral arithmetic expression, an INTEGER function) are asserted
      *> by pb40_integer_argument_positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB40NEGFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-F PIC 9V9 VALUE 6.5.
       01 W-R PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION CHAR(FUNCTION ABS(W-F)) TO W-R
           STOP RUN.
*>--- test
*> id: pb1420-combined-datetime-numeric-function-date
*> rules: [SR-8.4.3.2.3-11, AR-15.17.3-1]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR11 (cite.py --check 8.4.3.2.3 OK, rule 11) at 15.17.3 r1, "Argument-1 shall be in integer date
      *> form" (cite.py --check 15.17.3 OK), which 15.6 Table 21 types Int ("| COMBINED-DATETIME | Int1, Num2 | Num |"):
      *> a numeric function cannot be the integer date. Argument-2, typed Num (the standard numeric time form, which may
      *> carry fractional seconds), is unaffected: a numeric function there stays legal.
      *> kb/Work PB1420: the row typed both positions class numeric, so the integer-operand screen never ran on argument-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1420NEG4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(8)V9(5).
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION COMBINED-DATETIME(FUNCTION SQRT(4) 0)
           STOP RUN.
*>--- test
*> id: pb1420-random-numeric-function-seed
*> rules: [SR-8.4.3.2.3-11, AR-15.75.3-1]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR11: "A numeric function shall not be specified where an integer operand is required, even
      *> though a particular reference of the numeric function might yield an integer value" (cite.py --check
      *> 8.4.3.2.3 OK, rule 11). RANDOM's argument is typed Int in 15.6 Table 21 ("| RANDOM | Int1 | Num |") and 15.75.3
      *> r2 requires "zero or a positive integer" (cite.py --check 15.75.3 OK), so a numeric function such as SQRT -
      *> even SQRT(4), whose value is the integer 2 - is barred from the seed position.
      *> kb/Work PB1420: the Verified row typed the seed class numeric only ('n'), so the integer-operand screen never
      *> ran on it; FACTORIAL, whose rule is the same, was screened. The Table 21 drift test now derives every integer
      *> position from the standard's table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1420NEG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9V9(6).
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION RANDOM(FUNCTION SQRT(4))
           STOP RUN.
*>--- test
*> id: pb1421-goto-depending-numeric-function
*> rules: [SR-8.4.3.2.3-11, SR-14.9.17.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1421 — GO TO ... DEPENDING ON identifier-1 admits a function-identifier (ISO/IEC 1989:2023
      *> §2023:8.4.3.1.2 Format 1; positive pb1421_goto_depending_function_identifier), and the function's temporary
      *> item (§2023:8.4.3.2.4 GR1) is held to §2023:14.9.17.3 SR1: "Identifier-1 shall reference a numeric elementary
      *> data item that is an integer." SQRT is a NUMERIC function (§2023:15.2 type: Num), and §2023:8.4.3.2.3 SR11 says
      *> "A numeric function shall not be specified where an integer operand is required, even though a
      *> particular reference of the numeric function might yield an integer value" — SQRT(4) is 2, and is
      *> still refused (COBOL2324, the GO TO DEPENDING operand-class row).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1421NG.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO P1 P2 DEPENDING ON FUNCTION SQRT(4).
           STOP RUN.
       P1.
           STOP RUN.
       P2.
           STOP RUN.
*>--- test
*> id: pb1420-baseconvert-integer-function-unsigned-position
*> rules: [SR-8.4.3.2.3-12]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR12 (cite.py --check 8.4.3.2.3 "An integer function other than the integer form of the ABS
      *> function shall not be specified where an unsigned integer is required" -> OK) at 15.12.3 r1's below-base-11
      *> half: "if the base specified in argument-2 is less than 11, [argument-1] shall also be an unsigned integer
      *> data item or literal" (cite.py --check 15.12.3 OK). Base 10 is below 11 and FUNCTION INTEGER is an integer
      *> function other than ABS, so argument-1 is barred; the same call at base 16 is legal
      *> (conformance:cases/8.4.3.2-Function-identifier/pb1420_abs_integer_form_unsigned_position) because the unsigned-integer half no longer applies.
      *> IT COMPILED CLEAN AND ABORTED AT RUN TIME, kb/Work PB1420.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1420NEG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT(FUNCTION INTEGER(10) 10 16) TO W
           STOP RUN.
*>--- test
*> id: pb1420-concat-integer-function-unsigned-position
*> rules: [SR-8.4.3.2.3-12]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR12: "An integer function other than the integer form of the ABS function shall not be
      *> specified where an unsigned integer is required" (cite.py --check 8.4.3.2.3 OK, rule 12). 15.18.3 r3
      *> requires a numeric CONCAT argument to be an unsigned integer (cite.py --check 15.18.3 "If argument-1 or
      *> argument-2 is numeric, it shall be usage display or national and shall be an unsigned integer" -> OK), and
      *> FUNCTION INTEGER is an integer function (15.2 item 5) that is not ABS.
      *> The standard settles it on the function's TYPE, as SR11 does for an integer operand: INTEGER(3) yields the
      *> integer 3 and is still barred. The legal ABS form is conformance:cases/8.4.3.2-Function-identifier/pb1420_abs_integer_form_unsigned_position.
      *> IT COMPILED CLEAN AND ABORTED AT RUN TIME ('intrinsic string argument BoundComputedOperand'), kb/Work PB1420.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1420NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(FUNCTION INTEGER(3) "A") TO W
           STOP RUN.
*>--- test
*> id: pb1420_abs_integer_form_unsigned_position
*> rules: [SR-8.4.3.2.3-12]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1420 -- ISO 8.4.3.2.3 SR12 (cite.py --check 8.4.3.2.3 "An integer function other than the
      *> integer form of the ABS function shall not be specified where an unsigned integer is required" -> OK):
      *> the integer form of ABS is the ONE integer function that MAY stand where an unsigned integer is required.
      *> The two positions that require one are 15.18.3 r3 (CONCAT: "If argument-1 or argument-2 is numeric, it
      *> shall be usage display or national and shall be an unsigned integer") and 15.12.3 r1 (BASECONVERT: with a
      *> base below 11, "an unsigned integer data item or literal").
      *> ABS(-3) is 3 and ABS(N) over N = -42 is 42 (15.7.4 r1: the negation when the argument is negative); a numeric
      *> function's returned value used as text is its significant digits with no padding (CONFORMANCE.md item 92).
      *>   CONCAT(ABS(-3) "A")        = "3" + "A"                        = 3A
      *>   CONCAT("A" ABS(N) "Z")     = "A" + "42" + "Z"                  = A42Z
      *>   BASECONVERT(ABS(10) 10 16) = decimal 10 expressed in base 16   = A
      *> Base 16 is not below 11, so r1's unsigned-integer half does not apply and an INTEGER function is an ordinary
      *> numeric-string argument there: BASECONVERT(INTEGER(10) 16 2) reads the digits "10" in base 16 (sixteen) and
      *> writes them in base 2 = 10000. (The nested INTEGER function itself is the SR12 REJECT at CONCAT and at a base
      *> below 11: conformance:cases/8.4.3.2-Function-identifier/pb1420-concat-integer-function-unsigned-position.)
      *> CONCAT and BASECONVERT are COBOL 2023 functions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1420POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N   PIC S9(3) VALUE -42.
       01 W2  PIC XX.
       01 W4  PIC X(4).
       01 W1  PIC X.
       01 W5  PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CONCAT(FUNCTION ABS(-3) "A") TO W2
           DISPLAY "[" W2 "]"
           MOVE FUNCTION CONCAT("A" FUNCTION ABS(N) "Z") TO W4
           DISPLAY "[" W4 "]"
           MOVE FUNCTION BASECONVERT(FUNCTION ABS(10) 10 16) TO W1
           DISPLAY "[" W1 "]"
           MOVE FUNCTION BASECONVERT(FUNCTION INTEGER(10) 16 2) TO W5
           DISPLAY "[" W5 "]"
           GOBACK.
       END PROGRAM PB1420POS.
*>--- test
*> id: pb4830-baseconvert-folded-length-unsigned-position
*> rules: [SR-8.4.3.2.3-12]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR12 (cite.py --check 8.4.3.2.3 "An integer function other than the integer form of the ABS
      *> function shall not be specified where an unsigned integer is required" -> OK): FUNCTION LENGTH and
      *> FUNCTION BYTE-LENGTH are integer functions (15.2 item 5) other than ABS, so a position that requires an unsigned
      *> integer (CONCAT 15.18.3 r3; BASECONVERT 15.12.3 r1 below base 11) bars them whatever tree the binder gives them.
      *> This one is a BYTE-LENGTH the binder FOLDS to a literal (a fixed item).
      *> IT COMPILED CLEAN (CONCAT printed the length followed by the string), kb/Work PB4830.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4830NEG3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       01 FX PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT(FUNCTION BYTE-LENGTH(FX) 10 8) TO W
           STOP RUN.
*>--- test
*> id: pb4830-baseconvert-variable-group-length-unsigned-position
*> rules: [SR-8.4.3.2.3-12]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR12 (cite.py --check 8.4.3.2.3 "An integer function other than the integer form of the ABS
      *> function shall not be specified where an unsigned integer is required" -> OK): FUNCTION LENGTH and
      *> FUNCTION BYTE-LENGTH are integer functions (15.2 item 5) other than ABS, so a position that requires an unsigned
      *> integer (CONCAT 15.18.3 r3; BASECONVERT 15.12.3 r1 below base 11) bars them whatever tree the binder gives them.
      *> This one is the run-time LENGTH of a variable-length group (an unfolded sum).
      *> IT COMPILED CLEAN (CONCAT printed the length followed by the string), kb/Work PB4830.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4830NEG4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       01 N PIC 9 VALUE 2.
       01 VG.
          05 T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT(FUNCTION LENGTH(VG) 10 8) TO W
           STOP RUN.
*>--- test
*> id: pb4830-concat-folded-length-unsigned-position
*> rules: [SR-8.4.3.2.3-12]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR12 (cite.py --check 8.4.3.2.3 "An integer function other than the integer form of the ABS
      *> function shall not be specified where an unsigned integer is required" -> OK): FUNCTION LENGTH and
      *> FUNCTION BYTE-LENGTH are integer functions (15.2 item 5) other than ABS, so a position that requires an unsigned
      *> integer (CONCAT 15.18.3 r3; BASECONVERT 15.12.3 r1 below base 11) bars them whatever tree the binder gives them.
      *> This one is a LENGTH the binder FOLDS to a literal (a fixed item).
      *> IT COMPILED CLEAN (CONCAT printed the length followed by the string), kb/Work PB4830.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4830NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       01 FX PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(FUNCTION LENGTH(FX) "A") TO W
           STOP RUN.
*>--- test
*> id: pb4830-concat-variable-group-length-unsigned-position
*> rules: [SR-8.4.3.2.3-12]
*> portable: unverified
*>---
      *> ISO 8.4.3.2.3 SR12 (cite.py --check 8.4.3.2.3 "An integer function other than the integer form of the ABS
      *> function shall not be specified where an unsigned integer is required" -> OK): FUNCTION LENGTH and
      *> FUNCTION BYTE-LENGTH are integer functions (15.2 item 5) other than ABS, so a position that requires an unsigned
      *> integer (CONCAT 15.18.3 r3; BASECONVERT 15.12.3 r1 below base 11) bars them whatever tree the binder gives them.
      *> This one is the run-time LENGTH of a variable-length group (an unfolded sum).
      *> IT COMPILED CLEAN (CONCAT printed the length followed by the string), kb/Work PB4830.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4830NEG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       01 N PIC 9 VALUE 2.
       01 VG.
          05 T PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(FUNCTION LENGTH(VG) "A") TO W
           STOP RUN.
*>--- test
*> id: pb5922-concat-integer-function-unsigned-2002
*> rules: [SR-8.4.3.2.3-12]
*> portable: unverified
*>---
      *> kb/Work PB5922 - a diagnostic at --std 2002 cites the rule of 2002. §2002:8.4.2.2.2 SR10: "An integer function other than the
      *> integer form of the ABS function shall not be specified where an unsigned integer is required."
      *>   cite.py: OK  §2002:8.4.2.2.2 SR10
      *> FUNCTION CONCAT's numeric argument must be an unsigned integer and FUNCTION INTEGER is an integer function that is
      *> not ABS, so COBOL1627 names the rule of 2002 (CONCAT itself begins in COBOL-2023, which the edition gate also says).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5922U02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(10).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(FUNCTION INTEGER(3) "A") TO W
           STOP RUN.
