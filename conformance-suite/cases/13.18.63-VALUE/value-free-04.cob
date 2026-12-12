*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb505-table-value-no-occurs
*> rules: [SR-13.18.63.3-18]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR18: "A data description entry that contains the VALUE clause shall contain an
      *> OCCURS clause or be subordinate to a data description entry that contains an OCCURS clause."
      *> X carries neither, so the FROM phrase's subscript-1 identifies no table element at all.
      *> WHAT THIS FIXTURE PINS IS THE ATTRIBUTION (kb/Work PB505).  This program used to draw
      *> COBOL0899 - "a Format 2 (table) VALUE clause is recognized but currently supported only on a
      *> single-dimension table's own OCCURS entry ... not yet implemented" - a not-implemented NOTICE
      *> that sent the programmer to wait for a feature instead of to their own declaration, and the SAME
      *> text answered for the CONFORMING subordinate shape SR18 expressly permits.  SR18 carries no
      *> version proviso, so it is reported at all four editions; at 85 the COBOL0900 introduction
      *> gate for the format-2 VALUE is reported ALONGSIDE it, not instead of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB505N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(2) VALUE "AB" FROM (1).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb505_table_value_subordinate_odometer
*> rules: [SR-13.18.63.3-18, GR-13.18.63.4-12, GR-13.18.63.4-13, GR-13.18.63.4-14]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB505TV2.
      *> kb/Work PB505 at the FORMAT 2 (table) VALUE's INTRODUCTION EDITION (COBOL-2002, 13.18.63.2).
      *> 13.18.63.3 SR18/SR20/SR21 and 13.18.63.4 GR12-GR15 carry no version proviso, so the subordinate
      *> arm and the multi-dimension odometer behave here exactly as they do at 2023.  The dynamic-capacity
      *> legs of the 2023 golden are deliberately absent: OCCURS DYNAMIC is a 2014 construct.
      *> EXPECTED, derived from the spec (see conformance-suite/cases/13.18.63-VALUE/pb505_table_value_geometry.cob for the
      *> quoted rules):
      *>   1[AB|CD|AB]  SR18's subordinate arm + GR14's implied TO (3) + GR13's cyclic reuse
      *>   2[123|456]   GR12's odometer over a 2x3 table
      *>   3[AB/CD|AB/CD]  a GROUP entry's table VALUE, GR5's area deposit per occurrence
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S-GRP.
           05 S-TAB OCCURS 3.
               10 S-X PIC X(2) VALUES ARE "AB" "CD" FROM (1).
       01 M-GRP.
           05 M-ROW OCCURS 2.
               10 M-C PIC 9 OCCURS 3 VALUES ARE 1 2 3 4 5 6 FROM (1 1) TO (2 3).
       01 G-REC.
           05 G-T OCCURS 2 VALUE "ABCD" FROM (1) TO (2).
               10 G-P PIC X(2).
               10 G-Q PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "1[" S-X(1) "|" S-X(2) "|" S-X(3) "]"
           DISPLAY "2[" M-C(1 1) M-C(1 2) M-C(1 3) "|"
                        M-C(2 1) M-C(2 2) M-C(2 3) "]"
           DISPLAY "3[" G-P(1) "/" G-Q(1) "|" G-P(2) "/" G-Q(2) "]"
           GOBACK.
END PROGRAM PB505TV2.
*>--- test
*> id: pb553-value-subscript-sign-not-adjacent
*> rules: [SR-13.18.63.3-19]
*> portable: unverified
*>---
      *> kb/Work PB553 — the NEGATIVE half of the signed Format-2 VALUE subscript. The grammar rule
      *> `signedIntegerLiteral : (PLUS | MINUS)? INTEGERLIT` is a SUPERSET parse: the sign is its own token
      *> in these slots, so `( + 1 )` — a sign separated from its digits by a space — also parses. The
      *> standard does not admit it: ISO §2023:8.3.3.3.2 SR2 says "A literal shall not contain more than one sign
      *> character. If a sign is used, it shall appear as the leftmost character of the literal." A literal
      *> is ONE character-string, so a space between the sign and the digits makes two things out of one.
      *> SignedIntegerLiteral.Screen narrows it BY NAME (COBOL2155) on the token stream's own indices —
      *> ANTLR's GetText() strips the space, so `+ 1` and `+1` are indistinguishable to any caller that goes
      *> to the text. Rejected at every edition that HAS the Format 2 (table) VALUE clause, i.e. 2002 on;
      *> below 2002 the clause itself does not exist and the entry draws the introduction gate instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB553NAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-G.
           05  S-T PIC X(2) OCCURS 3 VALUE "AB" FROM ( + 1) TO (+3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY S-T(1)
           STOP RUN.
*>--- test
*> id: pb553_table_value_signed_subscript
*> rules: [SR-13.18.63.3-19]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB553SGN.
      *> kb/Work PB553 at the INTRODUCING EDITION of the slot: the Format 2 (table) VALUE clause is a
      *> COBOL-2002 addition (13.18.63.2), and its FROM/TO operands are printed `subscript-1` /
      *> `subscript-2` -- NOT `integer-n`.  That distinction is the whole rule:
      *>   5.5 1) "When the term 'integer-n' (n = 1, 2, ...) is used in a general format and associated
      *>          rules, it refers to a fixed-point integer literal that shall be unsigned and nonzero
      *>          unless otherwise specified in the associated rules."   <- does NOT reach these slots
      *>   13.18.63.3 SR19 "Subscript-1 and subscript-2 shall be integer numeric literals."
      *>   5.5 2) a) "if that operand is a literal, it shall be an integer literal, as defined in
      *>          8.3.3.3.2, Fixed-point numeric literals"
      *>   8.3.3.3.2 2) "A literal shall not contain more than one sign character.  If a sign is used, it
      *>          shall appear as the leftmost character of the literal.  If the literal is unsigned, the
      *>          literal is nonnegative."
      *> So a SIGNED integer literal is a conforming subscript here.  It used to be
      *> `error COBOL0001: unexpected '+'` at every edition that has the clause.
      *> EXPECTED, derived from the rules and never measured:
      *>   1[ABAB]   FROM (+1) TO (+3) seeds occurrences 1..3 -- 8.3.3.3.2 2) gives +1 the value 1 and +3
      *>             the value 3, and 13.18.63.4 GR13 reuses the one literal cyclically over the range.
      *>   2[XYXY]   the mixed spelling: an unsigned FROM with a signed TO is the same range as 1..2.
      *>   3[121212] the multi-dimension odometer with every subscript signed -- GR12 increments the least
      *>             inclusive subscript first, so a 2x3 table filled from (+1 +1) to (+2 +3) reads 1 2 in
      *>             each row.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S-GRP.
           05  S-T PIC X(2) OCCURS 3 VALUE "AB" FROM (+1) TO (+3).
       01  U-GRP.
           05  U-T PIC X(2) OCCURS 2 VALUE "XY" FROM (1) TO (+2).
       01  M-GRP.
           05  M-ROW OCCURS 2.
               10  M-C PIC 9 OCCURS 3 VALUES ARE 1 2 FROM (+1 +1) TO (+2 +3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "1[" S-T(1) S-T(3) "]"
           DISPLAY "2[" U-T(1) U-T(2) "]"
           DISPLAY "3[" M-C(1 1) M-C(1 2) M-C(1 3)
                        M-C(2 1) M-C(2 2) M-C(2 3) "]"
           GOBACK.
END PROGRAM PB553SGN.
*>--- test
*> id: pb3997-value-binary-usage-above-band
*> rules: [SR-13.18.63.3-2]
*> portable: unverified
*>---
*> kb/Work PB3997 - a VALUE literal outside the range the USAGE clause indicates is refused (COBOL1625).
*> ISO 1989:2023 13.18.63.3 SR2 - "If the category of the subject of the entry is numeric, all literals in the VALUE
*> clause shall be numeric and shall be permissible values within the range indicated by the PICTURE clause or the
*> USAGE clause." The band of a fixed-width binary usage is the native one of its byte width (13.18.60.4 GR12 allows
*> the implementor a wider range than the minimum; docs/CONFORMANCE.md DOC-A.1-206), so each entry below is one past
*> an edge of its usage's band, or far beyond it: BINARY-CHAR 255 and -129 and (SIGNED) 200, BINARY-CHAR UNSIGNED 256,
*> BINARY-SHORT 65535, BINARY-LONG 4294967295 and BINARY-DOUBLE 9223372036854775808. It shall be refused at every
*> edition that has the usage (the picture-digit span alone admitted all of them: BINARY-CHAR's three digits hold 255).
*> The in-band edges are pb3997_value_binary_usage_band_edges_2002.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3997ABOVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 BC USAGE BINARY-CHAR VALUE 255.
01 BCS USAGE BINARY-CHAR SIGNED VALUE 200.
01 BSH USAGE BINARY-SHORT VALUE 65535.
01 BL USAGE BINARY-LONG VALUE 4294967295.
01 BCU USAGE BINARY-CHAR UNSIGNED VALUE 256.
01 BCN USAGE BINARY-CHAR VALUE -129.
01 BD USAGE BINARY-DOUBLE VALUE 9223372036854775808.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY BC " " BCS " " BSH " " BL " " BCU " " BCN " " BD
    STOP RUN.
*>--- test
*> id: pb3997-value-binary-usage-condition-above-band
*> rules: [SR-13.18.63.3-2]
*> portable: unverified
*>---
*> kb/Work PB3997 - the level-88 arm of the USAGE range screen of pb3997-value-binary-usage-above-band.
*> ISO 1989:2023 13.18.63.3 SR2 - "If the category of the subject of the entry is numeric, all literals in the VALUE
*> clause shall be numeric and shall be permissible values within the range indicated by the PICTURE clause or the
*> USAGE clause" is an all-formats rule, and 13.18.63.4 GR19 gives a condition-name its conditional variable's
*> characteristics, so the BINARY-CHAR conditional variable's band (-128..127) bounds the literals of its
*> condition-names: the THRU end 200, the single value 300 and the WHEN SET TO FALSE value 128 are each refused at
*> every edition that has the usage (COBOL1625).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3997COND.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B6 USAGE BINARY-CHAR VALUE 0.
   88 B6-BIG VALUE 100 THRU 200.
   88 B6-FAR VALUE 300.
   88 B6-OFF VALUE 5 WHEN SET TO FALSE 128.
PROCEDURE DIVISION.
MAIN-PARA.
    IF B6-BIG DISPLAY "BIG" END-IF
    STOP RUN.
*>--- test
*> id: pb3997_value_binary_usage_band_edges_2002
*> rules: [SR-13.18.63.3-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3997 - the over-rejection guard for the USAGE half of the VALUE range screen
*> (pb3997-value-binary-usage-above-band and pb3997-value-binary-usage-condition-above-band).
*> ISO 1989:2023 13.18.63.3 SR2 - "If the category of the subject of the entry is numeric, all literals in the VALUE
*> clause shall be numeric and shall be permissible values within the range indicated by the PICTURE clause or the
*> USAGE clause." 13.18.60.4 GR12 lets the implementor allow a wider range than the minimum one for the fixed-width
*> binary usages; WiseOwl COBOL provides the native two's-complement band of each byte width (docs/CONFORMANCE.md
*> DOC-A.1-206): BINARY-CHAR SIGNED -128..127, UNSIGNED 0..255; BINARY-SHORT -32768..32767 / 0..65535; BINARY-LONG
*> -2147483648..2147483647 / 0..4294967295; BINARY-DOUBLE -9223372036854775808..9223372036854775807 /
*> 0..18446744073709551615. Every item below carries a value AT an edge of its band, so every one shall compile and
*> hold its literal; the condition-name at the band's edge is true. A literal one past an edge is the refused
*> sibling. The values are read back through comparisons, which are edition-independent. Every item prints OK.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3997EDGES.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C-LO  USAGE BINARY-CHAR VALUE -128.
01 C-HI  USAGE BINARY-CHAR VALUE 127.
01 C-UHI USAGE BINARY-CHAR UNSIGNED VALUE 255.
01 S-LO  USAGE BINARY-SHORT VALUE -32768.
01 S-UHI USAGE BINARY-SHORT UNSIGNED VALUE 65535.
01 L-LO  USAGE BINARY-LONG VALUE -2147483648.
01 L-UHI USAGE BINARY-LONG UNSIGNED VALUE 4294967295.
01 D-LO  USAGE BINARY-DOUBLE VALUE -9223372036854775808.
01 D-HI  USAGE BINARY-DOUBLE VALUE 9223372036854775807.
01 D-UHI USAGE BINARY-DOUBLE UNSIGNED VALUE 18446744073709551615.
01 C-LEVEL USAGE BINARY-CHAR VALUE 127.
   88 C-AT-EDGE VALUE 100 THRU 127.
PROCEDURE DIVISION.
MAIN-PARA.
    IF C-LO = -128 DISPLAY "C-LO OK" END-IF
    IF C-HI = 127 DISPLAY "C-HI OK" END-IF
    IF C-UHI = 255 DISPLAY "C-UHI OK" END-IF
    IF S-LO = -32768 DISPLAY "S-LO OK" END-IF
    IF S-UHI = 65535 DISPLAY "S-UHI OK" END-IF
    IF L-LO = -2147483648 DISPLAY "L-LO OK" END-IF
    IF L-UHI = 4294967295 DISPLAY "L-UHI OK" END-IF
    IF D-LO = -9223372036854775808 DISPLAY "D-LO OK" END-IF
    IF D-HI = 9223372036854775807 DISPLAY "D-HI OK" END-IF
    IF D-UHI = 18446744073709551615 DISPLAY "D-UHI OK" END-IF
    IF C-AT-EDGE DISPLAY "C-AT-EDGE OK" END-IF
    GOBACK.
END PROGRAM PB3997EDGES.
*>--- test
*> id: pb586-level88-literal-out-of-range
*> rules: [SR-13.18.63.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR2 (ALL FORMATS) - "If the category of the subject of the entry is numeric,
*> all literals in the VALUE clause shall be numeric and shall be permissible values within the range
*> indicated by the PICTURE clause or the USAGE clause." A condition-name has its conditional variable's
*> characteristics (13.18.63.4 GR19), so 12345 is outside PIC 9(2)'s range. MEASURED BEFORE: compiled clean
*> at every edition - a condition-name that can never be true - while the format-1 twin
*> 01 W2 PIC 9(2) VALUE 12345. was COBOL1625 (kb/Work PB586). The THROUGH-range end, the WHEN SET TO
*> FALSE literal, SR3's sign and the report-section (format 4) literal are pinned by ValueClauseScreenTests.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB586L88RNG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 9(2).
    88 C-BIG VALUE 12345.
PROCEDURE DIVISION.
MAIN.
    IF C-BIG DISPLAY "BIG" END-IF
    STOP RUN.
*>--- test
*> id: pb586-report-literal-out-of-range
*> rules: [SR-13.18.63.3-2]
*> portable: unverified
*>---
*> ISO 1989:2023 13.18.63.3 SR2 (ALL FORMATS) reaches format 4, the report section, as it reaches format 1:
*> "all literals in the VALUE clause shall be numeric and shall be permissible values within the range
*> indicated by the PICTURE clause". MEASURED BEFORE: compiled clean and PRINTED 45 - the literal silently
*> truncated to the printable item's two digit positions (kb/Work PB586's sibling sweep: the report arm
*> reached no part of the VALUE literal funnel but SR6's edition gate). (COBOL1625)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB586RPTRNG.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "pb586rptrng.txt".
DATA DIVISION.
FILE SECTION.
FD  PRT REPORT IS RP.
REPORT SECTION.
RD  RP PAGE LIMIT IS 10 LINES.
01  DET TYPE DE.
    02  LINE PLUS 1.
        03  COLUMN 1 PIC 9(2) VALUE 12345.
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT PRT.
    INITIATE RP.
    GENERATE DET.
    TERMINATE RP.
    CLOSE PRT.
    STOP RUN.
*>--- test
*> id: pb94-value-alphanumeric-on-numeric
*> rules: [SR-13.18.63.3-2]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR2: "If the category of the subject of the entry is numeric, all literals in the VALUE
      *> clause shall be numeric" - an alphanumeric literal on a numeric item (a digits-only one is the
      *> --permissive vendor leniency, stored as the number with a warning). kb/Work PB94.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB94N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 99 VALUE "7".
       PROCEDURE DIVISION.
           DISPLAY W.
           STOP RUN.
*>--- test
*> id: pb94-value-nonnumeric-on-numeric
*> rules: [SR-13.18.63.3-2]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR2 - an alphanumeric literal that is not even numeric in FORM on a numeric item is an error on
      *> both axes (it used to reach the C# backend as `abcL` - CS0103). kb/Work PB94.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB94N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9 VALUE "abc".
       PROCEDURE DIVISION.
           DISPLAY V.
           STOP RUN.
*>--- test
*> id: pb208-table-value-alphanumeric-on-numeric
*> rules: [SR-13.18.63.3-2, SR-13.18.63.3-16]
*> portable: unverified
*>---
      *> kb/Work PB208 half 1 - THE FORMAT 2 (TABLE) VALUE LITERAL IS SCREENED BY SR2 LIKE ANY OTHER.
      *> ISO 13.18.63.3 SR2 is an ALL FORMATS rule: "If the category of the subject of the entry is numeric,
      *> all literals in the VALUE clause shall be numeric and shall be permissible values within the range
      *> indicated by the PICTURE clause or the USAGE clause".  SR16 carries SRs 10-15 into format 2 as well
      *> ("Syntax rules 10, 11,12,13,14,and 15 above apply"), so a table VALUE literal is governed exactly as
      *> a format 1 one.  It was not: DataBinder.BuildTableValueSpecs' per-occurrence literals never reached
      *> ValidateValueCategory, so THIS program compiled CLEAN at strict 2023 (and seeded zeros) while its
      *> format 1 twin - conformance-suite/cases/13.18.63-VALUE/pb94-value-alphanumeric-on-numeric.cob - was COBOL1657.
      *> One funnel now serves both formats (DataBinder.ScreenValueLiteral).
      *>
      *> ALL FOUR EDITIONS reject, and COBOL1657 is present at every one of them: SR2 is edition-
      *> independent, so it is the .err substring here.  At COBOL-85 a SECOND diagnostic also fires - the
      *> Format 2 (table) VALUE clause is a COBOL-2002 addition, so the introduction gate reports COBOL0900
      *> as well (that arm is pinned on its own by ValueFormat2Tests.BelowIntroduction_Rejected0900).
      *>
      *> A digits-only alphanumeric literal on a numeric item is the CCVS vendor leniency: an error at strict
      *> (this file) and a warning plus the numeric store under --permissive, exactly as on format 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB208N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(2) VALUE "AA".
          05 B PIC 9(4) COMP OCCURS 2 VALUE "0012" FROM (1) TO (2).
          05 C PIC X(2) VALUE "CC".
       01 R REDEFINES G PIC X(8).
       PROCEDURE DIVISION.
           DISPLAY B(1) B(2) C.
           STOP RUN.
