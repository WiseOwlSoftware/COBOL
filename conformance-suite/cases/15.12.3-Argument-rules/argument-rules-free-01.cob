*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb2079-baseconvert-expression-base
*> rules: [AR-15.12.3-1]
*> portable: unverified
*>---
      *> PB2079 / PB4507 - ISO §2023:15.12.3 AR1: argument-2 and argument-3 "shall be positive nonzero numeric integer literals or data
      *> items". An arithmetic expression is neither a literal nor a data item (a function-identifier IS one, §2023:8.4.3.2.4 GR1, and
      *> is admitted: positive/pb4507_baseconvert_function_bases). This replaces the earlier negative that wrote a nested function
      *> and so refused legal source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2079EXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I8   PIC 99 VALUE 8.
       01 R    PIC X(40).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT("1A" I8 + 8 10) TO R
           DISPLAY "R=" R
           STOP RUN.
*>--- test
*> id: pb4507_baseconvert_function_bases
*> rules: [AR-15.12.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB4507 - ISO §2023:15.12.3 AR1: "Argument-2 and argument-3 shall be positive nonzero numeric integer literals or data
      *> items with unequal values in the range 2 to 16." (cite.py --check 15.12.3 OK). §2023:8.4.3.2.4 GR1: "A function-identifier
      *> references a temporary data item whose value is determined when the function is referenced at runtime." An integer
      *> function (§2023:15.2 GR5) returns an integer data item, so a base may be one; an arithmetic expression stays barred
      *> (negative/pb2079-baseconvert-expression-base) and so does a numeric function that is not an integer function.
      *> The screen used to bar every nested function.
      *>
      *> EXPECTED VALUES: "1A" in base 16 is 1 * 16 + 10 = 26 (§2023:15.12.4 RV1: the value of the digits expressed in the base of
      *> argument-3). FUNCTION INTEGER(16) and FUNCTION INTEGER(10) are the integers 16 and 10 (§2023:15.44), FUNCTION ABS(I16)
      *> is the integer 16 of an integer item, so each spelling below returns "26". FUNCTION LENGTH (§2023:15.50.1: "The type of
      *> this function is integer") of the variable-length group VG is the integer function it is whatever tree the binder
      *> lowers it to (a sum of the table's occurrences): with NV = 16 the group is 16 characters long, so the fourth
      *> spelling also returns "26" (review R1-1, the binder's statement and not the tree's shape decides).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4507BASECONV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I16  PIC 99 VALUE 16.
       01 NV   PIC 99 VALUE 16.
       01 VG.
          05 VE PIC X OCCURS 1 TO 20 DEPENDING ON NV.
       01 R    PIC X(40).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION BASECONVERT("1A" FUNCTION INTEGER(16) 10) TO R
           DISPLAY "FROM=" R
           MOVE FUNCTION BASECONVERT("1A" 16 FUNCTION INTEGER(10)) TO R
           DISPLAY "TO=" R
           MOVE FUNCTION BASECONVERT("1A" FUNCTION ABS(I16) FUNCTION INTEGER(10)) TO R
           DISPLAY "BOTH=" R
           MOVE FUNCTION BASECONVERT("1A" FUNCTION LENGTH(VG) 10) TO R
           DISPLAY "LENGTHVG=" R
           GOBACK.
       END PROGRAM PB4507BASECONV.
*>--- test
*> id: pb4635-baseconvert-parenthesized-argument-1
*> rules: [AR-15.12.3-1]
*> portable: unverified
*>---
      *> PB4635 review R3-1 - ISO §2023:15.12.3 AR1: "Argument-1 is the input data item to be converted and shall be a usage display or national
      *> data item or literal". (U2) is an arithmetic expression enclosed in parentheses (§2023:8.8.1.1), not the data item it encloses: the
      *> wrapper hid the item from the usage and unsigned-integer rules, and a signed or scaled item in parentheses converted to a wrong
      *> value or to an empty string where the bare spelling is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGBASECONVPARENARG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U2    PIC 99 VALUE 12.
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT((U2) 10 16) TO T.
           STOP RUN.
*>--- test
*> id: pb4635-baseconvert-parenthesized-bit-item
*> rules: [AR-15.12.3-1]
*> portable: unverified
*>---
      *> PB4635 review R1-1 - ISO §2023:15.12.3 AR1: "Argument-1 is the input data item to be converted and shall be a usage display or national
      *> data item or literal" (cite.py --check OK). BT is usage bit; (BT) is the boolean expression enclosing it (§2023:8.8.2), which holds the
      *> same bits, so BASECONVERT((BT) 10 16) is refused as BASECONVERT(BT 10 16) is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGBASECONVPARENBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BT    PIC 1(4) USAGE BIT VALUE B"1010".
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT((BT) 10 16) TO T.
           STOP RUN.
*>--- test
*> id: pb4635-baseconvert-parenthesized-literal
*> rules: [AR-15.12.3-1]
*> portable: unverified
*>---
      *> PB4635 - ISO §2023:15.12.3 AR1: "Argument-2 and argument-3 shall be positive nonzero numeric integer literals or data items ...". (10) is an
      *> arithmetic expression enclosed in parentheses (§2023:8.8.1.1), not the literal it encloses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGBASECONVPARENLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT("1A" 16 (10)) TO T.
           STOP RUN.
*>--- test
*> id: pb5805-baseconvert-plus-signed-literal
*> rules: [AR-15.12.3-1]
*> portable: unverified
*>---
      *> PB5805 (its sibling sweep) - ISO §2023:15.12.3 AR1: argument-1, "if the base specified in argument-2 is less than 11, shall
      *> also be an unsigned integer data item or literal". §2023:8.3.3.3.2 SR2: "If a sign is used, it shall appear as the leftmost
      *> character of the literal", so +101 is a signed literal though its value is positive; a compiler that judges the value
      *> (or asks only for '-') accepts it and fails. Refused with COBOL1642.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGBASECONVPLUSLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T     PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BASECONVERT(+101 2 10) TO T.
           STOP RUN.
*>--- test
*> id: pb59_numeric_literal_argument
*> rules: [AR-15.12.3-1, RV-15.12.4-1, RV-15.18.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB59 / RV-15.12.4-1, RV-15.18.4-1 — a numeric literal is a LEGAL string-channel argument for
      *> exactly the functions whose §15.x.3 rules admit one, and it renders as its own characters.
      *> §2023:15.18.3 AR1 lists class NUMERIC among CONCAT's argument classes and §2023:15.18.4 RV1 concatenates
      *> "all of the characters"; §2023:15.12.3 AR1 admits "an unsigned integer ... literal" as BASECONVERT
      *> argument-1 below base 11. Both shapes used to compile CLEAN and abort at RUN TIME with
      *> NotImplementedCobolFeatureException (the wrong-stage family): the renderer's string channel
      *> had no numeric-literal arm, pinned as designed by a drift test — the pin moved WITH the fix.
      *> The admission is PER-FUNCTION: NUMVAL and friends still refuse a numeric literal (the NUMVAL
      *> §2023:15.67.3 and NUMVAL-F §2023:15.69.3 rules exclude it). A nested FUNCTION LENGTH is no such literal: it is an
      *> integer function, which §2023:8.4.3.2.3 SR12 bars from CONCAT's unsigned-integer position (kb/Work PB4830).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59NUMLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A2    PIC X(2) VALUE "AB".
       01 B2    PIC X(2) VALUE "CD".
       01 R8    PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(A2 12) TO R8
           DISPLAY "CC12=[" R8 "]"
           MOVE FUNCTION BASECONVERT(255, 10, 16) TO R8
           DISPLAY "BC10=[" R8 "]"
           MOVE FUNCTION BASECONVERT(1010, 2, 16) TO R8
           DISPLAY "BC2 =[" R8 "]"
           GOBACK.
END PROGRAM PB59NUMLIT.
*>--- test
*> id: pb306_concat_usage_national
*> rules: [AR-15.12.3-1, RV-15.18.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB306 - ISO §2023:15.18.4 RV2, THE USAGE LIMB: "If argument-1 is of class or usage national, the
      *> function will return a national value." The §2023:15.18.1 table states the same in two rows, "Boolean usage
      *> National -> National" and "Numeric usage National -> National". §2023:13.18.60.3 SR12 makes both shapes
      *> legal data: "An elementary data item with usage national shall be described with a picture
      *> character-string that describes a boolean, national, national-edited, numeric, or numeric-edited data
      *> item." Their CATEGORY is numeric / boolean, which is why a category-only reader labelled the result
      *> alphanumeric (the companion negative golden pb306-concat-usage-national-to-an is the MOVE guard).
      *>
      *> EXPECTED VALUES, DERIVED FROM THE RULES:
      *>   §2023:15.18.4 RV1 - "all of the characters in argument-1 followed by all of the characters in argument-2":
      *>       NN1 1234 + NN2 5678 = 12345678; NB1 1010 + NB2 0011 = 10100011.
      *>   THE DISCRIMINATOR IS THE RECEIVER. Each result moves to a PIC N receiver - national-to-national,
      *>       valid in Table 16 (§2023:14.9.25.3 SR10) - and pads with spaces. The same MOVE to a PIC X receiver
      *>       is INVALID for a national sender and must be diagnosed; the companion negative golden
      *>       pb306-concat-usage-national-to-an pins that half. (BYTE-LENGTH cannot observe the result
      *>       directly: §2023:15.14.3 AR1 admits a literal, based entry, type-name or DATA ITEM, not a function.)
      *>   §2023:15.12.1's table (BASECONVERT, "National -> National") over §2023:15.12.3 AR1's "usage display or national
      *>       data item" argument: 1234 in base 10 is 4D2 in base 16 (4*256 + 13*16 + 2 = 1234), a national
      *>       value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB306CUN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NN1 PIC 9(4) USAGE NATIONAL VALUE 1234.
       01 NN2 PIC 9(4) USAGE NATIONAL VALUE 5678.
       01 NB1 PIC 1(4) USAGE NATIONAL VALUE B"1010".
       01 NB2 PIC 1(4) USAGE NATIONAL VALUE B"0011".
       01 RN  PIC N(10).
       01 RB  PIC N(10).
       01 RC  PIC N(5).
       PROCEDURE DIVISION.
           MOVE FUNCTION CONCAT(NN1 NN2) TO RN
           DISPLAY "NUMERIC-USAGE-NATIONAL [" RN "]"
           MOVE FUNCTION CONCAT(NB1 NB2) TO RB
           DISPLAY "BOOLEAN-USAGE-NATIONAL [" RB "]"
           MOVE FUNCTION BASECONVERT(NN1 10 16) TO RC
           DISPLAY "BASECONVERT-USAGE-NATIONAL [" RC "]"
           GOBACK.
END PROGRAM PB306CUN.
