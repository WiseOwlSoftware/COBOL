*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: intrinsics_byte_length
*> rules: [RV-15.50.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:15.14 BYTE-LENGTH — the byte-counting twin of FUNCTION LENGTH (§2023:15.50); the D7 distinction
      *> (P11 Step 7). A COMPILE-TIME FOLD. Per-usage byte widths are IMPLEMENTOR-DEFINED (§2023:13.18.60);
      *> WiseOwl COBOL's pinned widths (docs/rearchitecture/PHASE-11-scout-notes.md spec:byte-length +
      *> INTRINSICS_DESIGN): DISPLAY = 1 byte/position, NATIONAL = 2 bytes/position (UTF-16),
      *> BINARY(COMP) = StorageWidth (S9(4) -> 2), PACKED(COMP-3) = digits/2+1 (S9(5) -> 3), BINARY-CHAR = 1.
      *> The national probe proves BYTE-LENGTH != LENGTH (6 vs 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P11BYTELEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X    PIC X(5).
       01 WS-N    PIC N(3).
       01 WS-COMP PIC S9(4) USAGE COMP.
       01 WS-PACK PIC S9(5) USAGE COMP-3.
       01 WS-BC   USAGE BINARY-CHAR.
       01 WS-GRP.
          05 WS-G-A PIC X(3).
          05 WS-G-N PIC N(2).
       PROCEDURE DIVISION.
       MAIN.
      *> DISPLAY: 5 bytes = 5 positions.
           DISPLAY "BL-X=" FUNCTION BYTE-LENGTH(WS-X)
      *> NATIONAL: BYTE-LENGTH = 6 (2 bytes/position), FUNCTION LENGTH = 3 (positions) — the D7 divergence.
           DISPLAY "BL-N=" FUNCTION BYTE-LENGTH(WS-N)
           DISPLAY "LEN-N=" FUNCTION LENGTH(WS-N)
      *> BINARY S9(4): StorageWidth = 2 bytes.
           DISPLAY "BL-COMP=" FUNCTION BYTE-LENGTH(WS-COMP)
      *> PACKED S9(5): digits/2 + 1 = 3 bytes.
           DISPLAY "BL-PACK=" FUNCTION BYTE-LENGTH(WS-PACK)
      *> BINARY-CHAR: 1 byte.
           DISPLAY "BL-BC=" FUNCTION BYTE-LENGTH(WS-BC)
      *> Group: 3 (X(3)) + 2*2 (N(2)) = 7 bytes.
           DISPLAY "BL-GRP=" FUNCTION BYTE-LENGTH(WS-GRP)
      *> An alphanumeric literal (a valid §2023:15.14.3 literal argument): 5 bytes.
           DISPLAY "BL-LIT=" FUNCTION BYTE-LENGTH("ABCDE")
           GOBACK.
END PROGRAM P11BYTELEN.
*>--- test
*> id: pb3951_length_of_abs_below_2002
*> rules: [RV-15.50.4-3]
*> portable: unverified
*>---
      *> kb/Work PB3951, PB4296: the control for pb3951_length_of_numeric_function_result, which is accepted from COBOL 2002. FUNCTION ABS
      *> is a COBOL-2002 function (ISO/IEC 1989:2002 Annex F.2 item 78 lists it among the new intrinsic functions; tests/version-matrix/
      *> intrinsic-introductions.json), so a program that measures the returned value of ABS is refused below it, at 85, by name and by
      *> the true edition (COBOL1502 "introduced by ISO/IEC 1989:2002") however LENGTH measures the temporary; the same measurement of
      *> SQRT, PI, ANNUITY and NUMVAL is accepted at 2002 by pb3951_length_of_numeric_function_result_not_copied.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3951C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC S9(5)V99 VALUE -12.5.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION LENGTH(FUNCTION ABS(S))
           STOP RUN.
*>--- test
*> id: v59_length_agrees
*> rules: [RV-15.50.4-3]
*> accept: [2002, 2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V59LENAGREE.
      *> V59 DRIFT GUARD - THE CLASS, NOT THE INSTANCE.
      *> FUNCTION LENGTH RETURNS THE LENGTH IN ALPHANUMERIC CHARACTER
      *> POSITIONS (15.50.4 r3) AND FUNCTION BYTE-LENGTH THE LENGTH IN
      *> BYTES (15.14.4 r1). IN A SINGLE-BYTE-CHARACTER MODEL THEY
      *> CANNOT DISAGREE FOR ANY ITEM THAT IS NEITHER NATIONAL (2 BYTES
      *> PER POSITION, 13.18.60.4 GR8) NOR BOOLEAN (WHOSE UNIT IS A
      *> BOOLEAN POSITION, 15.50.4 r1). EVERY LINE HERE MUST BE "OK".
      *> NB 15.14.4 AND 15.50.4 ARE "RETURNED VALUE RULES", NOT GENERAL
      *> RULES - HENCE r<N>, NOT GR<N>. 13.18.60.4 REALLY IS GENERAL.
      *> THIS IS THE TEST THAT MAKES THE V59 DEFECT CLASS IMPOSSIBLE TO
      *> REINTRODUCE: IT COMPARES THE TWO ANSWERS THE COMPILER ACTUALLY
      *> EMITS, ACROSS EVERY FIXED-POINT USAGE AND EVERY WIDTH TIER.
      *> ⛔ IT IS NOT REDUNDANT WITH ImageWidthIsStorageWidthTests, AND
      *> THAT WAS MEASURED, NOT ASSUMED. THAT TEST PINS THE MODEL
      *> (ImageWidth == ByteWidth); THIS ONE PINS THE BINDER FOLD THAT
      *> READS IT. REPOINTING FUNCTION LENGTH AT DataItem.DisplayTextWidth
      *> - THE THIRD WIDTH V59 STEP 4 INTRODUCED, AND THE ONE PLAUSIBLE
      *> FUTURE DRIFT - TURNS THIS GOLDEN RED AT B-2 WHILE ALL 324
      *> MODEL-LEVEL FACTS STAY GREEN. THE MODEL TESTS ARE STRUCTURALLY
      *> BLIND TO WHICH WIDTH THE INTRINSIC ACTUALLY FOLDS TO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D-1     PIC 9.
       01 D-18    PIC S9(18).
       01 D-SEP   PIC S9(4) SIGN LEADING SEPARATE.
       01 B-2     PIC 9(2) COMP.
       01 B-4     PIC S9(4) COMP.
       01 B-9     PIC 9(9) COMP.
       01 B-18    PIC S9(18) COMP.
      *> THE 16-BYTE TIER (13.18.60.4 GR4 - STORAGE SUFFICIENT FOR THE
      *> RANGE THE PICTURE IMPLIES; S9(19) EXCEEDS 2**63-1). IT HAS NO
      *> OTHER CORPUS INSTANCE, SO WITHOUT THESE ROWS THE NEWEST WIDTH
      *> TIER IS THE ONE NOTHING WOULD NOTICE DRIFTING.
       01 B-19    PIC S9(19) COMP.
       01 B-31    PIC S9(31) COMP.
       01 P-1     PIC 9(1) COMP-3.
       01 P-4     PIC S9(4) COMP-3.
       01 P-18    PIC S9(18) COMP-3.
       01 P-19    PIC S9(19) COMP-3.
       01 A-7     PIC X(7).
       01 E-6     PIC ZZ,ZZ9.
       01 G-MIX.
          05 G-D   PIC 9(4).
          05 G-B   PIC S9(4) COMP.
          05 G-P   PIC 9(4) COMP-3.
          05 G-A   PIC X(3).
       01 T-OCC.
          05 T-E OCCURS 4 TIMES.
             10 T-B PIC 9(4) COMP.
             10 T-A PIC X(2).
       01 L PIC 9(3).
       01 B PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM CHECK-D-1
           PERFORM CHECK-D-18
           PERFORM CHECK-D-SEP
           PERFORM CHECK-B-2
           PERFORM CHECK-B-4
           PERFORM CHECK-B-9
           PERFORM CHECK-B-18
           PERFORM CHECK-B-19
           PERFORM CHECK-B-31
           PERFORM CHECK-P-1
           PERFORM CHECK-P-4
           PERFORM CHECK-P-18
           PERFORM CHECK-P-19
           PERFORM CHECK-A-7
           PERFORM CHECK-E-6
           PERFORM CHECK-G-MIX
           PERFORM CHECK-T-OCC
           GOBACK.
       CHECK-D-1.
           MOVE FUNCTION LENGTH(D-1) TO L
           MOVE FUNCTION BYTE-LENGTH(D-1) TO B
           PERFORM VERDICT.
       CHECK-D-18.
           MOVE FUNCTION LENGTH(D-18) TO L
           MOVE FUNCTION BYTE-LENGTH(D-18) TO B
           PERFORM VERDICT.
       CHECK-D-SEP.
           MOVE FUNCTION LENGTH(D-SEP) TO L
           MOVE FUNCTION BYTE-LENGTH(D-SEP) TO B
           PERFORM VERDICT.
       CHECK-B-2.
           MOVE FUNCTION LENGTH(B-2) TO L
           MOVE FUNCTION BYTE-LENGTH(B-2) TO B
           PERFORM VERDICT.
       CHECK-B-4.
           MOVE FUNCTION LENGTH(B-4) TO L
           MOVE FUNCTION BYTE-LENGTH(B-4) TO B
           PERFORM VERDICT.
       CHECK-B-9.
           MOVE FUNCTION LENGTH(B-9) TO L
           MOVE FUNCTION BYTE-LENGTH(B-9) TO B
           PERFORM VERDICT.
       CHECK-B-18.
           MOVE FUNCTION LENGTH(B-18) TO L
           MOVE FUNCTION BYTE-LENGTH(B-18) TO B
           PERFORM VERDICT.
       CHECK-B-19.
           MOVE FUNCTION LENGTH(B-19) TO L
           MOVE FUNCTION BYTE-LENGTH(B-19) TO B
           PERFORM VERDICT.
       CHECK-B-31.
           MOVE FUNCTION LENGTH(B-31) TO L
           MOVE FUNCTION BYTE-LENGTH(B-31) TO B
           PERFORM VERDICT.
       CHECK-P-1.
           MOVE FUNCTION LENGTH(P-1) TO L
           MOVE FUNCTION BYTE-LENGTH(P-1) TO B
           PERFORM VERDICT.
       CHECK-P-4.
           MOVE FUNCTION LENGTH(P-4) TO L
           MOVE FUNCTION BYTE-LENGTH(P-4) TO B
           PERFORM VERDICT.
       CHECK-P-18.
           MOVE FUNCTION LENGTH(P-18) TO L
           MOVE FUNCTION BYTE-LENGTH(P-18) TO B
           PERFORM VERDICT.
       CHECK-P-19.
           MOVE FUNCTION LENGTH(P-19) TO L
           MOVE FUNCTION BYTE-LENGTH(P-19) TO B
           PERFORM VERDICT.
       CHECK-A-7.
           MOVE FUNCTION LENGTH(A-7) TO L
           MOVE FUNCTION BYTE-LENGTH(A-7) TO B
           PERFORM VERDICT.
       CHECK-E-6.
           MOVE FUNCTION LENGTH(E-6) TO L
           MOVE FUNCTION BYTE-LENGTH(E-6) TO B
           PERFORM VERDICT.
       CHECK-G-MIX.
           MOVE FUNCTION LENGTH(G-MIX) TO L
           MOVE FUNCTION BYTE-LENGTH(G-MIX) TO B
           PERFORM VERDICT.
       CHECK-T-OCC.
           MOVE FUNCTION LENGTH(T-OCC) TO L
           MOVE FUNCTION BYTE-LENGTH(T-OCC) TO B
           PERFORM VERDICT.
       VERDICT.
           IF L = B
               DISPLAY "OK " L
           ELSE
               DISPLAY "BAD L=" L " B=" B
           END-IF.
END PROGRAM V59LENAGREE.
*>--- test
*> id: pb3951_length_of_numeric_function_result
*> rules: [RV-15.50.4-3, RV-15.14.4-1, DOC-A.1-92]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3951 (DOC-A.1-92). ISO §2023:8.4.3.2.1 makes a function-identifier the data item the evaluation of the function
      *> produces, §2023:15.4 puts the returned value in a temporary elementary data item, and §2023:15.50.4 RV3 / §2023:15.14.4 RV1 measure a
      *> data item that is neither boolean nor national "in alphanumeric character positions" / "in number of bytes". §2023:15.4.1
      *> leaves the temporary's characteristics and representation to the implementor under native arithmetic, so CLAUDE.md rule 1's
      *> precedence gives them to GnuCOBOL 3.2.0, and the temporary is the ONE item DISPLAY shows (pb3514_function_result_device_form*):
      *> LENGTH and BYTE-LENGTH measure it, and the answers below are its sizes. The first implementation measured a fixed
      *> S9(30) item and answered 30 for every numeric function.
      *> (1) ABS, MAX, MIN, an odd count's MEDIAN and a single argument's MEAN return the CONTENT of an argument, so the temporary
      *>     is a COPY of that argument's item and has its bytes: 7 for S9(5)V99 DISPLAY, 8 with a SIGN SEPARATE, 2 for S9(4) COMP,
      *>     5 for S9(7)V99 COMP-3, 4 and 8 for COMP-1 and COMP-2; a literal's field has a position for every digit written and one
      *>     for a sign written (-12.50 is 5, 12.50 is 4); a nested function hands its caller the temporary it made.
      *> (2) DATE-OF-INTEGER is an unsigned DISPLAY integer of eight digits, DAY-OF-INTEGER of seven.
      *> (3) Every other exact function is the item its VALUE describes: a value under 2**31 (2**32 unsigned) with at most 9
      *>     fraction digits is a 4-byte item, one under 2**63 (2**64) with at most 18 fraction digits an 8-byte item, any other the
      *>     DISPLAY item of its digits. So INTEGER(S) is 4, NUMVAL("-2147483648") 8, NUMVAL("4294967295") 4, NUMVAL("4294967296") 8,
      *>     NUMVAL("12345678901234567890123") 23. BYTE-LENGTH is the same number.
      *> Each line fails on a fixed-width answer, and the argument-copy lines fail on any width that is not the argument's own.
      *> Every line is identical to cobc 3.2.0 (the lines it differs on are pb3951_length_of_numeric_function_result_not_copied).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3951A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S   PIC S9(5)V99 VALUE -12.5.
       01 SEP PIC S9(5)V99 SIGN IS TRAILING SEPARATE VALUE -12.5.
       01 U   PIC 9(5)V99 VALUE 12.5.
       01 I1  PIC 9(3) VALUE 7.
       01 I2  PIC S9(3) VALUE -14.
       01 C4  PIC S9(4) COMP VALUE -3.
       01 C18 PIC S9(18) COMP VALUE -3.
       01 PK  PIC S9(7)V99 COMP-3 VALUE 5.25.
       01 PU  PIC 9(5) COMP-3 VALUE 5.
       01 F1  COMP-1 VALUE -1.5.
       01 F2  COMP-2 VALUE -1.5.
       01 BIG PIC 9(18) VALUE 123456789012345678.
       01 TB.
          05 TBE PIC S9(3)V9 OCCURS 3 VALUE 1.5.
       PROCEDURE DIVISION.
           DISPLAY "ABS-S=" FUNCTION LENGTH(FUNCTION ABS(S))
           DISPLAY "ABS-U=" FUNCTION LENGTH(FUNCTION ABS(U))
           DISPLAY "ABS-SEP=" FUNCTION LENGTH(FUNCTION ABS(SEP))
           DISPLAY "ABS-C4=" FUNCTION LENGTH(FUNCTION ABS(C4))
           DISPLAY "ABS-C18=" FUNCTION LENGTH(FUNCTION ABS(C18))
           DISPLAY "ABS-PK=" FUNCTION LENGTH(FUNCTION ABS(PK))
           DISPLAY "ABS-PU=" FUNCTION LENGTH(FUNCTION ABS(PU))
           DISPLAY "ABS-F1=" FUNCTION LENGTH(FUNCTION ABS(F1))
           DISPLAY "ABS-F2=" FUNCTION LENGTH(FUNCTION ABS(F2))
           DISPLAY "ABS-BIG=" FUNCTION LENGTH(FUNCTION ABS(BIG))
           DISPLAY "ABS-LIT-SIGNED=" FUNCTION LENGTH(FUNCTION ABS(-12.50))
           DISPLAY "ABS-LIT=" FUNCTION LENGTH(FUNCTION ABS(12.50))
           DISPLAY "ABS-LIT-ZEROS=" FUNCTION LENGTH(FUNCTION ABS(+007))
           DISPLAY "ABS-EXPR=" FUNCTION LENGTH(FUNCTION ABS(I1 + I2))
           DISPLAY "ABS-ABS=" FUNCTION LENGTH(FUNCTION ABS(FUNCTION ABS(PK)))
           DISPLAY "ABS-INTEGER=" FUNCTION LENGTH(FUNCTION ABS(FUNCTION INTEGER(S)))
           DISPLAY "MAX-S-U=" FUNCTION LENGTH(FUNCTION MAX(S U))
           DISPLAY "MAX-PK-S=" FUNCTION LENGTH(FUNCTION MAX(PK S))
           DISPLAY "MIN-PK-S=" FUNCTION LENGTH(FUNCTION MIN(PK S))
           DISPLAY "MAX-I=" FUNCTION LENGTH(FUNCTION MAX(I1 I2))
           DISPLAY "MAX-LITERALS=" FUNCTION LENGTH(FUNCTION MAX(5 12.50 007))
           DISPLAY "MAX-TABLE=" FUNCTION LENGTH(FUNCTION MAX(TBE(ALL)))
           DISPLAY "MAX-NESTED=" FUNCTION LENGTH(FUNCTION MAX(FUNCTION ABS(S) 3))
           DISPLAY "MEDIAN-ODD=" FUNCTION LENGTH(FUNCTION MEDIAN(I1 I2 7))
           DISPLAY "MEDIAN-EVEN=" FUNCTION LENGTH(FUNCTION MEDIAN(I1 I2))
           DISPLAY "MEAN-ONE=" FUNCTION LENGTH(FUNCTION MEAN(S))
           DISPLAY "MEAN-TWO=" FUNCTION LENGTH(FUNCTION MEAN(S U))
           DISPLAY "DATE-OF-INTEGER=" FUNCTION LENGTH(FUNCTION DATE-OF-INTEGER(100))
           DISPLAY "DAY-OF-INTEGER=" FUNCTION LENGTH(FUNCTION DAY-OF-INTEGER(100))
           DISPLAY "SUM=" FUNCTION LENGTH(FUNCTION SUM(I1 I2))
           DISPLAY "INTEGER=" FUNCTION LENGTH(FUNCTION INTEGER(S))
           DISPLAY "INTEGER-PART=" FUNCTION LENGTH(FUNCTION INTEGER-PART(S))
           DISPLAY "MOD=" FUNCTION LENGTH(FUNCTION MOD(I1 3))
           DISPLAY "FACTORIAL=" FUNCTION LENGTH(FUNCTION FACTORIAL(5))
           DISPLAY "NUMVAL-31=" FUNCTION LENGTH(FUNCTION NUMVAL("2147483647"))
           DISPLAY "NUMVAL-2-31=" FUNCTION LENGTH(FUNCTION NUMVAL("-2147483648"))
           DISPLAY "NUMVAL-2-32M=" FUNCTION LENGTH(FUNCTION NUMVAL("4294967295"))
           DISPLAY "NUMVAL-2-32=" FUNCTION LENGTH(FUNCTION NUMVAL("4294967296"))
           DISPLAY "NUMVAL-2-64=" FUNCTION LENGTH(FUNCTION NUMVAL("18446744073709551616"))
           DISPLAY "NUMVAL-FRAC9=" FUNCTION LENGTH(FUNCTION NUMVAL("0.123456789"))
           DISPLAY "NUMVAL-FRAC10=" FUNCTION LENGTH(FUNCTION NUMVAL("0.1234567891"))
           DISPLAY "NUMVAL-WIDE=" FUNCTION LENGTH(FUNCTION NUMVAL("12345678901234567890123"))
           DISPLAY "NUMVAL-ZEROS=" FUNCTION LENGTH(FUNCTION NUMVAL("12.50"))
           DISPLAY "BYTE-ABS=" FUNCTION BYTE-LENGTH(FUNCTION ABS(S))
           DISPLAY "BYTE-MAX=" FUNCTION BYTE-LENGTH(FUNCTION MAX(PK S))
           DISPLAY "BYTE-WIDE=" FUNCTION BYTE-LENGTH(FUNCTION NUMVAL("12345678901234567890123"))
           DISPLAY "BYTE-DATE=" FUNCTION BYTE-LENGTH(FUNCTION DATE-OF-INTEGER(100))
           GOBACK.
END PROGRAM PB3951A.
*>--- test
*> id: pb3951_length_of_numeric_function_result_not_copied
*> rules: [RV-15.50.4-3, RV-15.14.4-1, DOC-A.1-92]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3951 (DOC-A.1-92): where the size LENGTH and BYTE-LENGTH report for a numeric function's returned value DIFFERS from
      *> GnuCOBOL 3.2.0's, on purpose. ISO leaves the temporary's representation to the implementor (§2023:15.4.1), so CLAUDE.md rule 1's
      *> precedence follows GnuCOBOL only where its answer is a DESCRIPTION; each row here is a figure its temporary has that the value
      *> does not (the same rows pb3514_function_result_device_form_not_copied pins for DISPLAY). The expected values are derived from
      *> the determination, not copied from a run of cobc.
      *> 1. A BINARY64 RESULT IS A BINARY64 ITEM (kb/Work PB3505 declined GnuCOBOL's float image): SQRT, PI and ANNUITY return binary64
      *>    under native arithmetic (§2023:15.4.1), so the temporary is the 8 bytes of a binary64 item. GnuCOBOL gives it a DISPLAY temporary
      *>    of 96 digits for SQRT and PI and 38 for ANNUITY.
      *> 2. NO DIGIT IS INVENTED. GnuCOBOL's DISPLAY temporary takes its digit count from GMP's size ESTIMATE, which exceeds the true count
      *>    by one for -9223372036854775808 (20 there). The DISPLAY item here is exactly the value's 19 digits, and the value past
      *>    2**63 in magnitude, which fits no 8-byte binary item, is that DISPLAY item.
      *> 3. A CALL THE BINDER FOLDS INTO A LITERAL IS MEASURED AS THAT LITERAL'S FIELD. FUNCTION LENGTH(W-X) is 3 and the standard admits
      *>    it as a function-identifier argument (§2023:8.4.3.2.1 makes it a data item, §2023:15.50.3 AR1 admits any); GnuCOBOL refuses the folded
      *>    literal, and here its field has one digit position, so the length of that field is 1.
      *> 4. A COPY OF A USAGE NATIONAL ARGUMENT IS ITS ITEM'S POSITIONS AND ITS ITEM'S BYTES (review R1-1 of the PB3951 branch). MIN and MAX
      *>    return the CONTENT of an argument, so the temporary is a copy of that national item: FUNCTION LENGTH counts national character
      *>    positions (§2023:15.50.4 RV2: 5 for PIC S9(5) USAGE NATIONAL, 6 once SIGN IS LEADING SEPARATE adds a character position, §2023:13.18.52.4 GR6) and
      *>    FUNCTION BYTE-LENGTH the bytes of those positions (§2023:15.14.4 RV1: two per position, 10 and 12), exactly as for the item itself. GnuCOBOL
      *>    3.2.0 calls its national support unfinished and answers 10 to both, for the item and for its copy.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3951B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-X PIC X(3) VALUE "abc".
       01 NN PIC S9(5) USAGE NATIONAL VALUE -12.
       01 NU PIC 9(5) USAGE NATIONAL VALUE 12.
       01 NS PIC S9(5) USAGE NATIONAL SIGN IS LEADING SEPARATE VALUE -12.
       PROCEDURE DIVISION.
           DISPLAY "SQRT=" FUNCTION LENGTH(FUNCTION SQRT(4))
           DISPLAY "PI=" FUNCTION LENGTH(FUNCTION PI)
           DISPLAY "ANNUITY=" FUNCTION LENGTH(FUNCTION ANNUITY(0.05 3))
           DISPLAY "BYTE-SQRT=" FUNCTION BYTE-LENGTH(FUNCTION SQRT(4))
           DISPLAY "NEG-2-63=" FUNCTION LENGTH(FUNCTION NUMVAL("-9223372036854775808"))
           DISPLAY "NEG-2-63M=" FUNCTION LENGTH(FUNCTION NUMVAL("-9223372036854775809"))
           DISPLAY "FOLDED=" FUNCTION LENGTH(FUNCTION LENGTH(W-X))
           DISPLAY "BYTE-FOLDED=" FUNCTION BYTE-LENGTH(FUNCTION BYTE-LENGTH(W-X))
           DISPLAY "NAT-MIN=" FUNCTION LENGTH(FUNCTION MIN(NN NU))
           DISPLAY "BYTE-NAT-MIN=" FUNCTION BYTE-LENGTH(FUNCTION MIN(NN NU))
           DISPLAY "NAT-MAX=" FUNCTION LENGTH(FUNCTION MAX(NN NU))
           DISPLAY "BYTE-NAT-MAX=" FUNCTION BYTE-LENGTH(FUNCTION MAX(NN NU))
           DISPLAY "NAT-SEP=" FUNCTION LENGTH(FUNCTION MIN(NS NU))
           DISPLAY "BYTE-NAT-SEP=" FUNCTION BYTE-LENGTH(FUNCTION MIN(NS NU))
           GOBACK.
END PROGRAM PB3951B.
*>--- test
*> id: pb4308_length_physical_2014
*> rules: [RV-15.50.4-3, RV-15.14.4-1, FMT-15.50.2, FMT-15.14.2]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> PHYSICAL, THE KEYWORD OF FUNCTION LENGTH / BYTE-LENGTH, IS A 2014 INTRODUCTION (kb/Work PB4308).
      *> 15.50.2 prints  FUNCTION LENGTH ( argument-1 [ PHYSICAL ] )  and 15.14.2  FUNCTION BYTE-LENGTH
      *> ( argument-1 [ PHYSICAL ] ); the printed 2002 formats are  ( argument-1 )  alone, and below 2014 PHYSICAL is an
      *> ordinary user-defined word (reserved-words.json: r85 false, r2002 false, r2014 true). This test is the
      *> introducing edition's witness; its refusals below 2014 are pb4308-length-physical-below-2014 and
      *> pb4308-byte-length-physical-below-2014.
      *>
      *> What each line proves (WS-FIX is a FIXED-length group of 4 + 6 alphanumeric positions, so PHYSICAL changes
      *> nothing: 15.50.4 r8 and 15.14.4 r7 speak of a variable-length group only):
      *>   LENPHYS / LENPLAIN - 15.50.4 r3: the length in alphanumeric character positions = 10, with and without the keyword.
      *>   BYTPHYS / BYTPLAIN - 15.14.4 r1: the length in bytes = 10, with and without the keyword (usage DISPLAY, one byte per position).
      *>   ELEMPHYS - an elementary PIC X(4) item takes the keyword too: 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4308PHY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FIX.
          05 F1 PIC X(4).
          05 F2 PIC X(6).
       01 WS-ELEM PIC X(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION LENGTH(WS-FIX PHYSICAL)
           DISPLAY "LENPHYS=" R
           COMPUTE R = FUNCTION LENGTH(WS-FIX)
           DISPLAY "LENPLAIN=" R
           COMPUTE R = FUNCTION BYTE-LENGTH(WS-FIX PHYSICAL)
           DISPLAY "BYTPHYS=" R
           COMPUTE R = FUNCTION BYTE-LENGTH(WS-FIX)
           DISPLAY "BYTPLAIN=" R
           COMPUTE R = FUNCTION LENGTH(WS-ELEM PHYSICAL)
           DISPLAY "ELEMPHYS=" R
           GOBACK.
END PROGRAM PB4308PHY.
*>--- test
*> id: pb24_length_physical_keyword
*> rules: [RV-15.50.4-8, FMT-15.50.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PHYSICAL IS A KEYWORD OF FUNCTION LENGTH, NOT A SECOND ARGUMENT.
      *> 15.50.2's general format is  FUNCTION LENGTH ( argument-1 [ PHYSICAL ] ).
      *>
      *> ⛔ THIS GOLDEN EXISTS BECAUSE THE KEYWORD REJECTED LEGAL SOURCE (fix-queue PB24). The generic argument
      *> path counted PHYSICAL as an operand:
      *>     COBOL1504: FUNCTION LENGTH takes 1 argument(s); 2 given (ISO 15.3)
      *> It is now consumed exactly as ANYCASE is for the NUMVAL-C family, so no grammar change was needed - a
      *> bare word already parses as an argument context.
      *>
      *> ⚖ WHAT IT RETURNS IS AN IMPLEMENTOR DETERMINATION, and 15.50.4 r8's closing sentence is what makes it
      *> small: "If argument-1 is physically located where it is defined, LENGTH returns the same value that would
      *> be returned had the PHYSICAL argument not been specified." WiseOwl COBOL determines that a variable-length
      *> group IS physically located where it is defined - a program has no addressable out-of-line pointer to
      *> observe - so PHYSICAL is semantically transparent. Recorded in docs/CONFORMANCE.md per 4.2.16.
      *> That is the point of the two PAIRS below: each PHYSICAL form must equal its plain form exactly.
      *>
      *> ⚠ AND A GENUINE ARITY ERROR MUST STILL FIRE - consuming a keyword must not become "accept anything".
      *> The negative case is conformance-suite/cases/15.50-LENGTH/pb24-length-two-operands.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB24PHYS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-FIX.
          05 F1 PIC X(4).
          05 F2 PIC X(6).
       01 WS-VAR.
          05 V1 PIC X(4).
          05 VD PIC X DYNAMIC LENGTH.
       01 WS-NAME PIC X(20).
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION LENGTH(WS-FIX PHYSICAL)
           DISPLAY "FIXPHYS=" R
           COMPUTE R = FUNCTION LENGTH(WS-FIX)
           DISPLAY "FIXPLAIN=" R
           MOVE "XYZ" TO VD
           COMPUTE R = FUNCTION LENGTH(WS-VAR PHYSICAL)
           DISPLAY "VARPHYS=" R
           COMPUTE R = FUNCTION LENGTH(WS-VAR)
           DISPLAY "VARPLAIN=" R
      *> A reference-modified argument also takes the keyword (15.50.3 r1 admits the item; the keyword is
      *> orthogonal to which item argument-1 is).
           COMPUTE R = FUNCTION LENGTH(WS-NAME(1:5) PHYSICAL)
           DISPLAY "RMPHYS=" R
           GOBACK.
END PROGRAM PB24PHYS.
