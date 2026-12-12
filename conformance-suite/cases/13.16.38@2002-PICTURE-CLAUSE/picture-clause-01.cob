      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-pic38-cd-categories-locale
      *> rules: [2002-GR-13.16.38.3-1, 2002-GR-13.16.38.3-2, 2002-GR-13.16.38.3-3, 2002-GR-13.16.38.3-6, 2002-GR-13.16.38.4-14, 2002-GR-13.16.38.4-15]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Every item below is a record description entry under an OUTPUT
      *> CD, which implicitly redefines the CD's record area
      *> (§2002:A.1.2.2 SR9); PICTURE applies there as anywhere else.
      *> The communication facility is obsolete at 2002 (COBOL0903
      *> warning); the warning does not fail the case.
      *> §2002:13.16.38.3 GR1 - PIC N(3) and NBN USAGE NATIONAL define
      *>   national character positions: LENGTH 3, reference modification
      *>   NA(2:2) = "BC" counts national positions, BYTE-LENGTH 6 (the
      *>   implementor's national representation is UTF-16, two bytes a
      *>   position); PIC X(3) defines alphanumeric positions: LENGTH 3,
      *>   BYTE-LENGTH 3. Fails if N symbols were sized as alphanumeric.
      *> §2002:13.16.38.3 GR2 - the 'B' inserted into national-edited NE
      *>   is the national space (NE(2:1) = N" ", byte length 6), the
      *>   'B' in alphanumeric-edited XE is the alphanumeric space.
      *> §2002:13.16.38.3 GR3 - one item per category: alphabetic (AAA:
      *>   INITIALIZE ... REPLACING ALPHABETIC changes AL and leaves the
      *>   alphanumeric XA alone, §2002:14.8.19.3 GR5c.2), alphanumeric
      *>   (X(3)), alphanumeric-edited (XBX), boolean (111: MOVE B"1"
      *>   gives 100, zero fill, §2002:14.5.8 GR6; an alphanumeric
      *>   item would give "1  "), national (N(3)), national-edited
      *>   (NBN), numeric (999: MOVE 12 gives 012), numeric-edited
      *>   (ZZ9.99; and 99 BLANK WHEN ZERO, which BWZ makes numeric-
      *>   edited: MOVE 0 gives spaces, a numeric item would give 00).
      *> §2002:13.16.38.3 GR6 - A9X (contains X) and A9 / 9XX (two
      *>   different symbols) are alphanumeric: MOVE 7 / 12 left-justify
      *>   with space fill (§2002:14.5.8) - a numeric item would
      *>   right-justify with zero fill (07, 012).
      *> §2002:13.16.38.4 GR14 - LOCALE editing in a hypothetical item
      *>   then moved: larger item right-justified with space fill
      *>   (L9 "    34.50"), right-end truncation (34.567 -> 34.56),
      *>   left truncation of a suppressed-zero space with no exception
      *>   (L5 "34.50"), and left truncation of a significant digit
      *>   setting EC-LOCALE-SIZE (the declarative runs).
      *> §2002:13.16.38.4 GR15 - Format 2 Z suppression: all-Z zero
      *>   value gives all spaces (LZ); leading-Z only (form a) puts
      *>   spaces before the decimal point (LA "     .05").
       >>TURN EC-LOCALE-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PIC38A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 NA  PIC N(3).
           05 NE  PIC NBN USAGE NATIONAL.
           05 XA  PIC X(3).
           05 XE  PIC XBX.
           05 AL  PIC AAA.
           05 AN  PIC A9X.
           05 A9  PIC A9.
           05 NX  PIC 9XX.
           05 BO  PIC 111.
           05 NU  PIC 999.
           05 BZ  PIC 99 BLANK WHEN ZERO.
           05 E1  PIC ZZ9.99.
           05 L9  PIC ZZ9.99 LOCALE IS US SIZE IS 9.
           05 L5  PIC ZZ9.99 LOCALE IS US SIZE IS 5.
           05 LZ  PIC ZZZ.ZZ LOCALE IS US SIZE IS 8.
           05 LA  PIC ZZZ.99 LOCALE IS US SIZE IS 8.
       PROCEDURE DIVISION.
       DECLARATIVES.
       LSIZE SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-SIZE.
       LSIZE-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS(1:14).
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE N"ABC" TO NA
           MOVE N"XY" TO NE
           MOVE "PQR" TO XA
           MOVE "UV" TO XE
           MOVE "ABC" TO AL
           MOVE 12 TO AN
           MOVE 7 TO A9
           MOVE 12 TO NX
           MOVE B"1" TO BO
           MOVE 12 TO NU
           MOVE 0 TO BZ
           MOVE 1.5 TO E1
           DISPLAY "GR1 LEN NA=" FUNCTION LENGTH(NA)
                   " BYTES NA=" FUNCTION BYTE-LENGTH(NA)
                   " LEN XA=" FUNCTION LENGTH(XA)
                   " BYTES XA=" FUNCTION BYTE-LENGTH(XA)
           IF NA(2:2) = N"BC"
               DISPLAY "GR1 NA(2:2)=BC"
           ELSE
               DISPLAY "GR1 NA(2:2) WRONG"
           END-IF
           DISPLAY "GR1 NA=[" NA "] XA=[" XA "]"
           DISPLAY "GR2 NE=[" NE "] LEN NE=" FUNCTION LENGTH(NE)
                   " BYTES NE=" FUNCTION BYTE-LENGTH(NE)
                   " XE=[" XE "]"
           IF NE(2:1) = N" "
               DISPLAY "GR2 NE INSERT IS NATIONAL SPACE"
           ELSE
               DISPLAY "GR2 NE INSERT WRONG"
           END-IF
           IF XE(2:1) = " "
               DISPLAY "GR2 XE INSERT IS SPACE"
           ELSE
               DISPLAY "GR2 XE INSERT WRONG"
           END-IF
           DISPLAY "GR3 AL=[" AL "] BO=[" BO "] NU=[" NU "] BZ=[" BZ
                   "] E1=[" E1 "]"
           INITIALIZE AL REPLACING ALPHABETIC DATA BY "QQQ"
           INITIALIZE XA REPLACING ALPHABETIC DATA BY "QQQ"
           DISPLAY "GR3 INIT AL=[" AL "] XA=[" XA "]"
           IF NU IS NUMERIC
               DISPLAY "GR3 NU NUMERIC"
           END-IF
           DISPLAY "GR6 AN=[" AN "] A9=[" A9 "] NX=[" NX "]"
           MOVE 34.5 TO L9
           DISPLAY "GR14 L9=[" L9 "]"
           MOVE 34.567 TO L9
           DISPLAY "GR14 L9T=[" L9 "]"
           MOVE 34.5 TO L5
           DISPLAY "GR14 L5=[" L5 "]"
           MOVE 134.5 TO L5
           DISPLAY "GR14 AFTER L5 OVERFLOW"
           MOVE 0 TO LZ
           DISPLAY "GR15 LZ0=[" LZ "]"
           MOVE 5.25 TO LZ
           DISPLAY "GR15 LZ=[" LZ "]"
           MOVE 0.05 TO LA
           DISPLAY "GR15 LA=[" LA "]"
           GOBACK.
       END PROGRAM G2PIC38A.
      *>--- test
      *> id: g2002-pic-float-edited-exponent-4-refused
      *> rules: [2002-GR-13.16.38.3-12]
      *>---
      *> §2002:13.16.38.3 GR12 - "The exponent shall be '+9', '+99',
      *>   '+999', or '+9(n)' where n = 1, 2, or 3."  +9999 is four
      *>   digits (COBOL-2014 admits it, §2014:13.18.40.3 GR12), so a
      *>   COBOL-2002 compiler must refuse the PICTURE; accepting it
      *>   fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PFB2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +9.9E+9999.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
      *>--- test
      *> id: g2002-pic-float-edited-bounds-accepted
      *> rules: [2002-GR-13.16.38.3-12, 2002-SR-13.16.38.2-6]
      *> accept: [2002]
      *>---
      *> §2002:13.16.38.3 GR12 - "The exponent shall be '+9', '+99',
      *>   '+999', or '+9(n)' where n = 1, 2, or 3."  B is the longest
      *>   exponent 2002 allows (+999) and C the shortest (+9).
      *> §2002:13.16.38.2 SR6 - the digit positions of a numeric-edited
      *>   item "shall range from 1 through 31", counted over both parts of a
      *>   floating-point item (GR12 b; §2002:13.16.38.4 GR8): A carries 27 + 1 digits in
      *>   its significand and 3 in its exponent = 31, the most allowed.
      *> Each symbol is counted in the size of the item (§2002:13.16.38.3
      *>   GR13, the symbols 'E' and the signs among them), so
      *>   A  +9(27).9E+999  is 1 + 27 + 1 + 1 + 1 + 4 = 35 positions,
      *>   B  +9.9E+999      is 1 + 1 + 1 + 1 + 1 + 4 = 9 positions,
      *>   C  +9.9E+9        is 1 + 1 + 1 + 1 + 1 + 2 = 7 positions.
      *> Fails if the compiler refuses a bound the rule allows: the
      *> later editions' four-digit exponent and 36 digits are refused
      *> only below them (g2002-pic-float-edited-exponent-4-refused and
      *> g2002-pic-float-edited-significand-32-refused).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PFB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +9(27).9E+999.
       01  B PIC +9.9E+999.
       01  C PIC +9.9E+9.
       01  N PIC 99.
       01  NX REDEFINES N PIC XX.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(A) TO N
           DISPLAY "A=" NX
           MOVE FUNCTION LENGTH(B) TO N
           DISPLAY "B=" NX
           MOVE FUNCTION LENGTH(C) TO N
           DISPLAY "C=" NX
           GOBACK.
       END PROGRAM G2PFB1.
      *>--- test
      *> id: g2002-pic-cd-locale-symbols-and-locale
      *> rules: [2002-GR-13.16.38.3-17, 2002-GR-13.16.38.4-11]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Every PICTURE ... LOCALE item below is a record description
      *> entry under an OUTPUT CD, which may implicitly redefine the
      *> CD record area (§2002:A.1.1.2); the rules reach it there. The
      *> communication facility is obsolete at 2002 (COBOL0903
      *> warning); the warning does not fail the case.
      *> §2002:13.16.38.3 GR17 - the format 2 symbol meanings:
      *>   Z  ZZ9.99 <- 5.25 gives "  5.25": each Z holding a leading
      *>      zero becomes a space (Z1 line).
      *>   9  999.99 <- 5.25 gives "005.25": a 9 always holds a digit,
      *>      even a leading zero (N9 line).
      *>   .  ZZ9.99 <- 12.5 gives " 12.50": the decimal separator
      *>      ("." in en-US) is inserted and the value is aligned on
      *>      the '.' (D1 line).
      *>   +  +$ZZ9.99 is signed: -5.25 edits with the locale's
      *>      negative sign "-" before the currency string, 5.25 with
      *>      "+" (S- and S+ lines), and de-editing -5.25 back gives a
      *>      negative value (a de-editing MOVE, §2002:14.8.24.3 GR3).
      *>      $ZZ9.99 has no '+' and is unsigned: -5.25
      *>      edits as "$  5.25" and de-edits to +5.25 (U line).
      *>   cs the currency string comes from the locale: "$" for en-US
      *>      (every $ line).
      *> §2002:13.16.38.4 GR11 - LOCALE IS US names locale-name-1, so
      *>   en-US edits ("$1") and de-edits (the S- round trip) it; $9
      *>   LOCALE with no locale-name uses the CURRENT locale, which
      *>   the suite harness pins to the invariant locale
      *>   (WISEOWL_COBOL_USER_LOCALE=INVARIANT), whose currency string is
      *>   U+00A4: ORD = code point + 1 = 165, never printed. Fails if
      *>   either item used the other's locale.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PICLC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS     PIC S999V99.
       01  WSHOW  PIC -999.99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 LZ  PIC ZZ9.99 LOCALE IS US SIZE IS 6.
           05 LN  PIC 999.99 LOCALE IS US SIZE IS 6.
           05 LS  PIC +$ZZ9.99 LOCALE IS US SIZE IS 8.
           05 LU  PIC $ZZ9.99 LOCALE IS US SIZE IS 7.
           05 LN1 PIC $9 LOCALE IS US SIZE IS 2.
           05 LC1 PIC $9 LOCALE SIZE IS 2.
       PROCEDURE DIVISION.
           MOVE 5.25 TO LZ
           DISPLAY "Z1=[" LZ "]"
           MOVE 5.25 TO LN
           DISPLAY "N9=[" LN "]"
           MOVE 12.5 TO LZ
           DISPLAY "D1=[" LZ "]"
           MOVE -5.25 TO LS
           DISPLAY "S-=[" LS "]"
           MOVE LS TO WS
           MOVE WS TO WSHOW
           DISPLAY "S- BACK=" WSHOW
           MOVE 5.25 TO LS
           DISPLAY "S+=[" LS "]"
           MOVE -5.25 TO LU
           MOVE LU TO WS
           MOVE WS TO WSHOW
           DISPLAY "U=[" LU "] BACK=" WSHOW
           MOVE 1 TO LN1
           DISPLAY "NAMED=[" LN1 "]"
           MOVE 1 TO LC1
           IF FUNCTION ORD(LC1(1:1)) = 165 AND LC1(2:1) = "1"
               DISPLAY "CURRENT LOCALE USED"
           ELSE
               DISPLAY "CURRENT LOCALE WRONG " FUNCTION ORD(LC1(1:1))
           END-IF
           MOVE LC1 TO WS
           MOVE WS TO WSHOW
           DISPLAY "CURRENT BACK=" WSHOW
           GOBACK.
       END PROGRAM G2PICLC.
      *>--- test
      *> id: g2pic01_cd_record_picture
      *> rules: [2002-GR-13.16.38.3-4, 2002-GR-13.16.38.3-5, 2002-GR-13.16.38.3-8, 2002-GR-13.16.38.3-9, 2002-GR-13.16.38.3-15, 2002-GR-13.16.38.4-8, 2002-GR-13.16.38.4-10, 2002-GR-13.16.38.4-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> PICTURE on items of a record description entry that follows
      *> a CD entry (§2002:A.1.1); the CD facility draws the obsolete
      *> warning COBOL0903. Named locales only (en-US, id-ID, en-IN),
      *> so the result does not depend on the current locale.
      *> LEN line - §2002:13.16.38.3 GR4: size is the count of symbols
      *>   that are positions: AAA 3, XXX 3, 111 3 boolean positions
      *>   (§2002:15.39.3 RV1), NN 2 national positions (RV2), S9V99 3
      *>   (S without SEPARATE and V are not counted, GR13), 99CR 4,
      *>   ZZ9.99 6, -9.99E+99 9.
      *> F1/F2 - §2002:13.16.38.4 GR8: zero edited into a floating-
      *>   point item has zero digits and positive signs: 0 into
      *>   -9.99E+99 is " 0.00E+00" ('-' positive is a space, GR5
      *>   Table 9); -0.0 into +9.9E+999 is "+0.0E+000". Fails if the
      *>   minus of -0.0 survives.
      *> L2/L3 - §2002:13.16.38.4 GR10: BLANK WHEN ZERO beats locale
      *>   editing: zero gives 12 spaces in L2, while L3 (the same
      *>   picture, no BWZ) gives "0.00" right-justified (GR14 a,
      *>   GR15 a); 42 into L2 is "42.00" right-justified.
      *> L4/L5/L6 - §2002:13.16.38.4 GR12: separators and group size
      *>   come from LC_MONETARY: en-US 1,234,567.89, id-ID
      *>   1.234.567,89, en-IN 12,34,567.89 (a group of 3, then 2),
      *>   each right-justified in SIZE 14. Fails if any is hardcoded.
      *> INITIALIZE line - §2002:14.8.19.3 GR5 replaces only items of
      *>   the named categories: A1 (GR5 alphabetic) becomes QQQ while
      *>   X1 (alphanumeric) keeps XYZ; B1 (GR8 boolean) becomes 010;
      *>   N1 (GR9 national) becomes QZ; K1 (numeric) keeps 12; E1 and
      *>   the format 2 item L4 (§2002:13.16.38.3 GR15, numeric-edited)
      *>   take 7. Fails if any item lands in the wrong category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PIC01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US"
           LOCALE IDN IS "id-ID"
           LOCALE IND IS "en-IN".
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 A1 PIC AAA.
           05 X1 PIC XXX.
           05 B1 PIC 111.
           05 N1 PIC NN.
           05 K1 PIC 99.
           05 S1 PIC S9V99.
           05 C1 PIC 99CR.
           05 E1 PIC ZZ9.99.
           05 F1 PIC -9.99E+99.
           05 F2 PIC +9.9E+999.
           05 L2 PIC ZZZ9.99 LOCALE IS US SIZE IS 12
                 BLANK WHEN ZERO.
           05 L3 PIC ZZZ9.99 LOCALE IS US SIZE IS 12.
           05 L4 PIC ZZZZZZ9.99 LOCALE IS US SIZE IS 14.
           05 L5 PIC ZZZZZZ9.99 LOCALE IS IDN SIZE IS 14.
           05 L6 PIC ZZZZZZ9.99 LOCALE IS IND SIZE IS 14.
       PROCEDURE DIVISION.
           DISPLAY "LEN A1 " FUNCTION LENGTH(A1)
                   " X1 " FUNCTION LENGTH(X1)
                   " B1 " FUNCTION LENGTH(B1)
                   " N1 " FUNCTION LENGTH(N1)
                   " S1 " FUNCTION LENGTH(S1)
                   " C1 " FUNCTION LENGTH(C1)
                   " E1 " FUNCTION LENGTH(E1)
                   " F1 " FUNCTION LENGTH(F1)
           MOVE 0 TO F1
           MOVE -0.0 TO F2
           DISPLAY "F1=[" F1 "] F2=[" F2 "]"
           MOVE 0 TO L2
           MOVE 0 TO L3
           DISPLAY "L2=[" L2 "] L3=[" L3 "]"
           MOVE 42 TO L2
           DISPLAY "L2=[" L2 "]"
           MOVE 1234567.89 TO L4 L5 L6
           DISPLAY "L4=[" L4 "] L5=[" L5 "] L6=[" L6 "]"
           MOVE "ABC" TO A1
           MOVE "XYZ" TO X1
           MOVE B"101" TO B1
           MOVE N"XY" TO N1
           MOVE 12 TO K1
           INITIALIZE CDREC
               REPLACING ALPHABETIC DATA BY "QQQ"
                         BOOLEAN DATA BY B"010"
                         NATIONAL DATA BY N"QZ"
                         NUMERIC-EDITED DATA BY 7
           DISPLAY "A1=[" A1 "] X1=[" X1 "] B1=[" B1 "] N1=[" N1
                   "] K1=[" K1 "]"
           DISPLAY "E1=[" E1 "] L4=[" L4 "]"
           GOBACK.
       END PROGRAM G2PIC01.
      *>--- test
      *> id: g2-pic38-cd-editing
      *> rules: [2002-GR-13.16.38.4-1, 2002-GR-13.16.38.4-2, 2002-GR-13.16.38.4-3, 2002-GR-13.16.38.4-4, 2002-GR-13.16.38.4-6, 2002-GR-13.16.38.4-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Every edited item below is a record description entry under an
      *> OUTPUT CD, which implicitly redefines the CD's record area
      *> (§2002:A.1.2.2 SR9). The communication facility is obsolete at
      *> 2002 (COBOL0903 warning); the warning does not fail the case.
      *> §2002:13.16.38.4 GR1 - one item per editing type: simple
      *>   insertion (CM 9,999 / AE / NE), special insertion (the '.' of
      *>   E1), fixed insertion (FX $999.99CR), floating insertion
      *>   (PA ++++.++, CA $$$$.$$, MA ----.--), zero suppression with
      *>   spaces (ZA, ZL) and with asterisks (SA).
      *> §2002:13.16.38.4 GR2 (Table 8) - alphanumeric-edited AE and
      *>   national-edited NE take simple insertion only; the floating-
      *>   point edited FP (+9.99E+99) takes fixed '+' and special '.' in
      *>   the significand and no editing in the exponent.
      *> §2002:13.16.38.4 GR3 - B 0 / , appear at the positions their
      *>   symbols hold (AE "AB CD/E0F", NE "AB CD0E/F", CM "1,234").
      *> §2002:13.16.38.4 GR4 - '.' appears at its own position ("1.50",
      *>   "***.**").
      *> §2002:13.16.38.4 GR6 - floating insertion: all-positions form
      *>   (b) with zero gives all spaces; nonzero behaves as form (a):
      *>   one sign/currency just before the first nonzero digit or the
      *>   decimal point (Table 10: '-' gives space for positive); the
      *>   second floating symbol bounds the digits so 12345 truncates to
      *>   345 ($$$9, +++9); an embedded '/' is part of the string and
      *>   takes the floating character (PS "  +123").
      *> §2002:13.16.38.4 GR7 - zero suppression: all-Z zero gives all
      *>   spaces (ZA, SL with an embedded '/'), all-'*' zero gives
      *>   asterisks with the decimal separator kept (SA "***.**"),
      *>   leading-Z form (a) keeps the fraction (ZL "   .00").
      *> Each leg fails if the editing type is applied at the wrong
      *> position, the zero-value form is wrong, or truncation differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PIC38B.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 PA  PIC ++++.++.
           05 CA  PIC $$$$.$$.
           05 MA  PIC ----.--.
           05 SA  PIC ***.**.
           05 ZA  PIC ZZZ.ZZ.
           05 ZL  PIC ZZZ.99.
           05 E1  PIC 9.99.
           05 CT  PIC $$$9.
           05 PT  PIC +++9.
           05 SL  PIC ZZ/ZZ.
           05 PS  PIC ++/++9.
           05 CM  PIC 9,999.
           05 FX  PIC $999.99CR.
           05 AE  PIC XXBXX/X0X.
           05 NE  PIC NNBNN0N/N.
           05 FP  PIC +9.99E+99.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 0 TO PA CA MA SA ZA ZL SL
           DISPLAY "Z0 PA=[" PA "] CA=[" CA "] MA=[" MA "]"
           DISPLAY "Z0 SA=[" SA "] ZA=[" ZA "] ZL=[" ZL "] SL=[" SL "]"
           MOVE 1.5 TO PA CA MA SA ZA ZL E1
           DISPLAY "V1 PA=[" PA "] CA=[" CA "] MA=[" MA "]"
           DISPLAY "V1 SA=[" SA "] ZA=[" ZA "] ZL=[" ZL "] E1=[" E1 "]"
           MOVE -0.05 TO PA MA
           DISPLAY "NEG PA=[" PA "] MA=[" MA "]"
           MOVE 12345 TO CT PT
           DISPLAY "TRUNC CT=[" CT "] PT=[" PT "]"
           MOVE 12 TO SL
           MOVE 123 TO PS
           DISPLAY "EMB SL=[" SL "] PS=[" PS "]"
           MOVE 1234 TO CM
           MOVE -12.3 TO FX
           DISPLAY "SIMPLE CM=[" CM "] FIXED FX=[" FX "]"
           MOVE "ABCDEFG" TO AE
           DISPLAY "AE=[" AE "]"
           MOVE N"ABCDEFG" TO NE
           DISPLAY "NE=[" NE "]"
           MOVE 123 TO FP
           DISPLAY "FP=[" FP "]"
           GOBACK.
       END PROGRAM G2PIC38B.
      *>--- test
      *> id: pb5650-locale-picture-refused-at-1985
      *> rules: [2002-GR-13.16.38.4-13]
      *>---
      *> The PICTURE LOCALE phrase and the SPECIAL-NAMES LOCALE clause
      *> are COBOL 2002 features (§2002:13.16.38.4 GR13); a 1985 compile
      *> refuses the program with COBOL0900.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5650N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE BRA IS "pt-BR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L7 PIC +ZZZ9.99 LOCALE IS BRA SIZE IS 14.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE -1234.5 TO L7
           STOP RUN.
      *>--- test
      *> id: pb5650-locale-no-currency-symbol-no-space
      *> rules: [2002-GR-13.16.38.4-13, 2002-GR-13.16.38.4-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.3 GR17 - a currency string is included only when
      *>   the picture carries the currency symbol; a locale-edited
      *>   picture with none has no currency-to-value separation, so
      *>   the locale's sep_by_space adds no space (de-DE: none after
      *>   the value; pt-BR, nl-NL: none after the sign).
      *> §2002:13.16.38.4 GR14 - the data is right justified, with space
      *>   fill for the leftmost positions.
      *> §2002:13.16.38.4 GR13 - the '+' sign is placed as the locale
      *>   specifies (nl-NL positive '+', pt-BR negative '-').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5650A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE"
           LOCALE BRA IS "pt-BR"
           LOCALE NED IS "nl-NL".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L5 PIC ZZZZZZ9.99 LOCALE IS GER SIZE IS 14.
       01 L7 PIC +ZZZ9.99 LOCALE IS BRA SIZE IS 14.
       01 L8 PIC +ZZZ9.99 LOCALE IS NED SIZE IS 14.
       PROCEDURE DIVISION.
           MOVE 1234567.89 TO L5
           MOVE -1234.5 TO L7
           MOVE 1234.5 TO L8
           DISPLAY "L5=[" L5 "] L7=[" L7 "] L8=[" L8 "]"
           GOBACK.
       END PROGRAM PB5650A.
      *>--- test
      *> id: g2002-pic-cd-sr1-group-picture
      *> rules: [2002-SR-13.16.38.2-1]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR1 - PICTURE on a group item
      *> G1 has two subordinate entries, so it is not elementary.
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P201.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 G1 PIC X(2).
              10 H1 PIC X.
              10 H2 PIC X.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-p-scaling-legal-forms
      *> rules: [2002-SR-13.16.38.2-1, 2002-SR-13.16.38.2-5, 2002-SR-13.16.38.2-12, 2002-SR-13.16.38.2-13, 2002-SR-13.16.38.2-14, 2002-SR-13.16.38.2-15]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> Every item below is a record description entry written after
      *> an OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2: "may be implicitly redefined by user-specified
      *> record description entries"; "are explained in 8.5.1.2,
      *> Levels, and in 13.14, Data description entry"), so the PICTURE
      *> syntax rules reach it. The communication facility is obsolete
      *> at 2002 (COBOL0903 warning); the warning does not fail the case.
      *> Each item writes a form the rules leave legal; the program must
      *> compile and run (the refusals are the sibling cases
      *> g2002-pic-cd-sr1/sr12/sr13/sr14/sr15-*).
      *> §2002:13.16.38.2 SR1 - PICTURE only at the elementary level: GA
      *>   is a group with no PICTURE; X1..X4 are elementary with one.
      *>   LENGTH(GA) = 3+3+2+2 = 10 (§2002:15.39.3 RV3, §2002:13.16.38.3
      *>   GR4). Fails if the group is taken as elementary or refused.
      *> §2002:13.16.38.2 SR5 - "PIC is an abbreviation for PICTURE":
      *>   X1 PIC 9(3) and X2 PICTURE 9(3), X3 PIC IS X(2) and X4
      *>   PICTURE IS X(2) are the same descriptions; MOVE 12 gives 012
      *>   in both (zero fill, §2002:14.8.24.3 GR4b), so GA = 012012ABAB.
      *> §2002:13.16.38.2 SR12 - a continuous string of 'P's at the
      *>   rightmost (P1 S99PP, P3 99PPV) or leftmost (P2 SVPP99, P4 PP9)
      *>   digit positions. §2002:13.16.38.3 GR13: 'P' is not counted in
      *>   the size of the item, 'V' is not, and 'S' is counted only with
      *>   SIGN ... SEPARATE: LENGTH P1=2 P2=2 P3=2 P4=1. The algebraic
      *>   value assumes zero in each 'P' position (used in a numeric
      *>   comparison and a move from an item with 'P'): P1 holds -1200,
      *>   P2 -0.0012 (V then PP then 99: the 9s are the 10**-3 and
      *>   10**-4 positions); P3 moved to 9(6).9(6) edits to
      *>   004500.000000 and P4 to 000000.007000 (§2002:13.16.38.4
      *>   GR4 special insertion).
      *>   Fails if a 'P' is stored or its scaling is ignored.
      *> §2002:13.16.38.2 SR13 - no item with 'P' carries '.'.
      *> §2002:13.16.38.2 SR14 - 'S' first (S99PP, SVPP99); the sign is
      *>   operational: P1 < 0 and P2 < 0 hold.
      *> §2002:13.16.38.2 SR15 - 'V' immediately precedes the first 'P'
      *>   (SVPP99) or follows the last 'P' (99PPV).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P2OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WE  PIC 9(6).9(6).
       01  WL1 PIC 99.
       01  WL2 PIC 99.
       01  WL3 PIC 99.
       01  WL4 PIC 99.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 GA.
              10 X1 PIC 9(3).
              10 X2 PICTURE 9(3).
              10 X3 PIC IS X(2).
              10 X4 PICTURE IS X(2).
           05 P1 PIC S99PP.
           05 P2 PIC SVPP99.
           05 P3 PIC 99PPV.
           05 P4 PIC PP9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(GA) TO WL1
           DISPLAY "SR1 LEN GA=" WL1
           MOVE 12 TO X1 X2
           MOVE "AB" TO X3 X4
           DISPLAY "SR5 GA=[" GA "]"
           IF X1 = X2 AND X1 = 12
               DISPLAY "SR5 X1=X2=12"
           ELSE
               DISPLAY "SR5 X1/X2 WRONG"
           END-IF
           MOVE FUNCTION LENGTH(P1) TO WL1
           MOVE FUNCTION LENGTH(P2) TO WL2
           MOVE FUNCTION LENGTH(P3) TO WL3
           MOVE FUNCTION LENGTH(P4) TO WL4
           DISPLAY "LEN P1=" WL1 " P2=" WL2 " P3=" WL3 " P4=" WL4
           MOVE -1200 TO P1
           MOVE -0.0012 TO P2
           MOVE 4500 TO P3
           MOVE 0.007 TO P4
           IF P1 = -1200 AND P1 < 0
               DISPLAY "P1=-1200"
           ELSE
               DISPLAY "P1 WRONG"
           END-IF
           IF P2 = -0.0012 AND P2 < 0
               DISPLAY "P2=-0.0012"
           ELSE
               DISPLAY "P2 WRONG"
           END-IF
           IF P3 = 4500
               DISPLAY "P3=4500"
           ELSE
               DISPLAY "P3 WRONG"
           END-IF
           IF P4 = 0.007
               DISPLAY "P4=0.007"
           ELSE
               DISPLAY "P4 WRONG"
           END-IF
           MOVE P3 TO WE
           DISPLAY "P3 WE=" WE
           MOVE P4 TO WE
           DISPLAY "P4 WE=" WE
           GOBACK.
       END PROGRAM G2P2OK.
      *>--- test
      *> id: g2002u-pic-cd-sr10-v-twice
      *> rules: [2002-SR-13.16.38.2-10]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR10 - 'V' twice
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry (§2002:A.1.2.2 SR9), so the rule reaches it:
      *> 'V' may appear only once. The compiler must refuse the
      *> program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PU10.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS CDDC
           TEXT LENGTH IS CDTL
           STATUS KEY IS CDSK
           ERROR KEY IS CDEK
           SYMBOLIC DESTINATION IS CDSD.
       01  CDREC.
           05 P1 PIC 9V9V9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
      *>--- test
      *> id: g2002-pic-cd-sr12-p-in-middle
      *> rules: [2002-SR-13.16.38.2-12]
      *> portable: unverified
      *>---
      *> §2002:13.16.38.2 SR12 - 'P' between digit positions
      *> 9P9: the 'P' is at neither the leftmost nor the rightmost digit.
      *> The entry sits in a record description entry written after an
      *> OUTPUT CD entry, an ordinary data description entry there
      *> (§2002:A.1.1.2), so the rule reaches it. The compiler must
      *> refuse the program; accepting it fails the case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2P212.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 P1 PIC 9P9.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED".
           STOP RUN.
