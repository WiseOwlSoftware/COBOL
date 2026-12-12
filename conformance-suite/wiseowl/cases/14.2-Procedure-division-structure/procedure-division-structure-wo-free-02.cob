*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3677_format1_sdidi_expression
*> rules: [GR-14.2.3-9, GR-14.2.3-10]
*> accept: [2014, 2023]
*> files: [pb3677_en_callee.cbl]
*> portable: unverified
*> main: yes
*> build: ["pb3677_en_callee.cbl > PB3677EN", "{self}"]
*>---
      *> kb/Work PB3677, the arithmetic-expression sibling of pb3677_format1_sdidi_function_value: a STANDARD-DECIMAL
      *> expression is an SDIDI value, and a CALL whose formal the activating element cannot see (here a CALL by program-
      *> prototype name, whose details come from the REPOSITORY entry) cut the value to 6 fraction digits BEFORE the formal's
      *> COMPUTE. ISO 14.2.3 GR9, the second regime (a program for which there is a program-specifier), and GR10 fill a
      *> numeric formal by a COMPUTE that does not round:
      *>   cite.py --check 14.2.3 "if the formal parameter is numeric, a COMPUTE statement without the ROUNDED phrase"
      *>   -> OK  14.2.3 9)  (General rules)
      *> so the formal PIC 9V9(12) takes the value of the expression truncated at ITS twelfth fraction digit, not at the
      *> activating element's sixth. EXPECTED OUTPUT, derived (R = LN * 10 ** 12, the 13 digits of the formal's value):
      *>   BY CONTENT (2 / 3) = 0.666666666666666... in the SDIDI -> truncated at 12 digits 0.666666666666 -> R = 0666666666666
      *>                        (not 0.666667 and not the rounded 0.666666666667; the 6-digit floor gave 0666666000000)
      *>   BY VALUE   (1 / 8) = 0.125 exactly                      -> R = 0125000000000
      *> PB3677EN and PB3677EV (its BY VALUE twin) are compiled apart, into PB3677EN.dll beside this program (the
      *> build step), so the program-specifiers' details come from the external repository (12.3.8.4 GR10 c); kb/Work PB2103:
      *> PB3677EN used to be a program contained in PB3677EM, which no specifier can name - 12.3.8.3 SR14).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3677EM.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3677EN
           PROGRAM PB3677EV.
       PROCEDURE DIVISION.
       MAIN.
           CALL PB3677EN USING BY CONTENT (2 / 3)
           CALL PB3677EV USING BY VALUE (1 / 8)
           STOP RUN.
       END PROGRAM PB3677EM.
*>--- test
*> id: pb3570_numeric_literal_group_formal
*> rules: [GR-14.2.3-9, GR-14.9.25.4-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3570, docs/CONFORMANCE.md D-B4: A NUMERIC LITERAL SENT TO A GROUP STORES ITS
*> DIGITS ONLY - through a CALL and an INVOKE as through a MOVE. ISO 14.2.3 GR9, second
*> regime: for "a program and the NESTED phrase" and "a method", a BY CONTENT argument is
*> moved into a record of the FORMAL's description, "otherwise, a MOVE statement":
*>   cite.py --check 14.2.3 "otherwise, a MOVE statement"
*>   -> OK  14.2.3 9)  (General rules)
*> and when the formal is a GROUP that is 14.9.25.4 GR4's non-elementary move:
*>   cite.py --check 14.9.25.4 "except that there is no conversion of data from one form of internal representation to another"
*>   -> OK  14.9.25.4 4)  (General rules)
*> A numeric literal has no internal representation to preserve, and the standard is silent on
*> what a literal sent to a group stores. The owner's determination (2026-10-23, GnuCOBOL's
*> literal data) is the digits of the literal's value without sign or decimal point, the
*> characters an elementary alphanumeric receiver takes (GR6 a), "the operational sign is not
*> moved"). The group formals below hold one PIC X(5) item, so the record is left-aligned and
*> space filled to the right (14.6.8.5).
*> EXPECTED OUTPUT, derived (C: the CALL ... AS NESTED lane, I: the INVOKE lane):
*>   C:1  BY CONTENT -456   -> [456  ]
*>   C:2  BY CONTENT +456   -> [456  ]
*>   C:3  BY CONTENT 456    -> [456  ] (unsigned, the control)
*>   C:4  BY CONTENT -4.56  -> [456  ] (sign and decimal point are not digits)
*>   C:5  BY CONTENT 1.5E+3 -> [15   ] (a floating-point literal sends its significand digits as written,
*>        D-B4 and pb3570_floating_literal_group_move; not 1500)
*>   I:1..I:5 the same five literals through INVOKE -> the same five records.
*> Before the fix C:1 and I:1 showed [-456 ], C:2 and I:2 [+456 ] and C:4 and I:4 [-4.56].
IDENTIFICATION DIVISION.
CLASS-ID. PB3570K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE CLASS PB3570K.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MX.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    DISPLAY "I:X [" LXA "]"
    GOBACK.
END METHOD MX.
END OBJECT.
END CLASS PB3570K.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3570M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB3570K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE PB3570K.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3570X" AS NESTED USING BY CONTENT -456
    CALL "PB3570X" AS NESTED USING BY CONTENT +456
    CALL "PB3570X" AS NESTED USING BY CONTENT 456
    CALL "PB3570X" AS NESTED USING BY CONTENT -4.56
    CALL "PB3570X" AS NESTED USING BY CONTENT 1.5E+3
    INVOKE PB3570K "NEW" RETURNING O
    INVOKE O "MX" USING BY CONTENT -456
    INVOKE O "MX" USING BY CONTENT +456
    INVOKE O "MX" USING BY CONTENT 456
    INVOKE O "MX" USING BY CONTENT -4.56
    INVOKE O "MX" USING BY CONTENT 1.5E+3
    GOBACK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3570X.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    DISPLAY "C:X [" LXA "]"
    GOBACK.
END PROGRAM PB3570X.
END PROGRAM PB3570M.
*>--- test
*> id: pb3613_numeric_function_group_formal
*> rules: [GR-14.2.3-9, GR-14.9.25.4-4]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3613, docs/CONFORMANCE.md D-B4: A NUMERIC FUNCTION VALUE SENT TO A GROUP STORES ITS
*> DIGITS ONLY - through a CALL and an INVOKE as through a MOVE (pb3613_numeric_function_group_move),
*> as a numeric literal does (pb3570_numeric_literal_group_formal). ISO 14.2.3 GR9, second regime:
*> a BY CONTENT argument is moved into a record of the FORMAL's description, "otherwise, a MOVE statement":
*>   cite.py --check 14.2.3 "otherwise, a MOVE statement"
*>   -> OK  14.2.3 9)  (General rules)
*> The conformance rule of a BY CONTENT argument into a group formal is "the same as for a MOVE statement
*> with the argument as the sending operand" (14.8.2.2 rule 2):
*>   cite.py --check 14.8.2.2 "If the argument is passed by content, the conformance rules are the same as for a MOVE statement"
*>   -> OK  14.8.2.2 2)  (Group items)
*> and a function-identifier is a MOVE sending operand (14.9.25.4 GR1), so the argument conforms - it was
*> refused as if it were an arithmetic expression, which is no MOVE sender (COBOL1688 at the CALL ... AS NESTED,
*> and the INVOKE lane crossed the temporary's own text, -15). Its value is stored as the group move
*> stores it, 14.9.25.4 GR4, "no conversion of data from one form of internal representation to another":
*>   cite.py --check 14.9.25.4 "except that there is no conversion of data from one form of internal representation to another"
*>   -> OK  14.9.25.4 4)  (General rules)
*> A numeric function states no representation (15.2 4), 15.4.1), so the owner's determination for the literal
*> is the one for the value: its digits, with neither sign nor decimal point. The group formals below hold one
*> PIC X(5) item, so the record is left-aligned and space filled to the right (14.6.8.5). N = -15, M = -1.5.
*> EXPECTED OUTPUT, derived (C: CALL ... AS NESTED, the formal known; D: a Format-1 CALL, the formal
*> unseen by the activating element; I: the INVOKE lane):
*>   n:1  BY CONTENT FUNCTION MIN(N 3)   -> value -15  -> [15   ]
*>   n:2  BY CONTENT FUNCTION MIN(M 3)   -> value -1.5 -> [15   ]
*>   n:3  BY CONTENT FUNCTION INTEGER(M) -> value -2   -> [2    ]
*>   n:4  BY CONTENT FUNCTION MAX(N 3)   -> value 3    -> [3    ] (unsigned, the control)
*>   n:5  BY CONTENT FUNCTION LENGTH(VG) -> value 5    -> [5    ] (VG is a variable-length group: 2 + CNT 3; the binder lowers
*>        the call to an arithmetic sum, which is still the function-identifier's value and no arithmetic expression)
*> for each of C, D and I. Before the fix C refused every one (COBOL1688), D showed the 38-digit zoned image of
*> the value cell (zeros in the first five positions) and I the temporary's own signed text (-15, -1.5, -2).
IDENTIFICATION DIVISION.
CLASS-ID. PB3613K INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE CLASS PB3613K.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MX.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    DISPLAY "I:X [" LXA "]"
    GOBACK.
END METHOD MX.
END OBJECT.
END CLASS PB3613K.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3613M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB3613K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE PB3613K.
01 N PIC S99 VALUE -15.
01 M PIC S99V9 VALUE -1.5.
01 CNT PIC 9 VALUE 3.
01 VG.
   05 VH PIC X(2).
   05 VT PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3613X" AS NESTED USING BY CONTENT FUNCTION MIN(N 3)
    CALL "PB3613X" AS NESTED USING BY CONTENT FUNCTION MIN(M 3)
    CALL "PB3613X" AS NESTED USING BY CONTENT FUNCTION INTEGER(M)
    CALL "PB3613X" AS NESTED USING BY CONTENT FUNCTION MAX(N 3)
    CALL "PB3613X" AS NESTED USING BY CONTENT FUNCTION LENGTH(VG)
    CALL "PB3613W" USING BY CONTENT FUNCTION MIN(N 3)
    CALL "PB3613W" USING BY CONTENT FUNCTION MIN(M 3)
    CALL "PB3613W" USING BY CONTENT FUNCTION INTEGER(M)
    CALL "PB3613W" USING BY CONTENT FUNCTION MAX(N 3)
    CALL "PB3613W" USING BY CONTENT FUNCTION LENGTH(VG)
    INVOKE PB3613K "NEW" RETURNING O
    INVOKE O "MX" USING BY CONTENT FUNCTION MIN(N 3)
    INVOKE O "MX" USING BY CONTENT FUNCTION MIN(M 3)
    INVOKE O "MX" USING BY CONTENT FUNCTION INTEGER(M)
    INVOKE O "MX" USING BY CONTENT FUNCTION MAX(N 3)
    INVOKE O "MX" USING BY CONTENT FUNCTION LENGTH(VG)
    GOBACK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3613X.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    DISPLAY "C:X [" LXA "]"
    GOBACK.
END PROGRAM PB3613X.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3613W.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    DISPLAY "D:X [" LXA "]"
    GOBACK.
END PROGRAM PB3613W.
END PROGRAM PB3613M.
*>--- test
*> id: pb3677_format1_sdidi_function_value
*> rules: [GR-14.2.3-9, GR-14.9.25.4-4]
*> accept: [2002, 2014, 2023]
*> files: [pb3677_n_callee.cbl]
*> portable: unverified
*> main: yes
*> build: ["pb3677_n_callee.cbl > PB3677N", "{self}"]
*>---
*> kb/Work PB3677, docs/CONFORMANCE.md D-B4: A NUMERIC FUNCTION'S VALUE CROSSES AT ITS OWN VALUE, NEVER AT A SCALE THE
*> ACTIVATING ELEMENT CHOSE. A Format-1 CALL cannot see the formal, so it evaluated the argument receiver-less and cut it to
*> 6 fraction digits BEFORE any formal could: the same BY CONTENT argument sent the value's digits to a nested program and
*> to a MOVE, and the 6-digit cut to a Format-1 callee (the value 2 reached it as 2000000).
*> ISO 14.2.3 GR9, first regime, moves the argument into a record without conversion:
*>   cite.py --check 14.2.3 "That argument is moved to this allocated record without conversion"
*>   -> OK  14.2.3 9)  (General rules)
*> and the second regime fills a numeric formal by a COMPUTE that truncates, so only the FORMAL cuts the value:
*>   cite.py --check 14.2.3 "if the formal parameter is numeric, a COMPUTE statement without the ROUNDED phrase"
*>   -> OK  14.2.3 9)  (General rules)
*> A plain-group formal takes the digits of a numeric function's value (14.9.25.4 GR4, D-B4; kb/Work PB3613):
*>   cite.py --check 14.9.25.4 "except that there is no conversion of data from one form of internal representation to another"
*>   -> OK  14.9.25.4 4)  (General rules)
*> The values are NUMVAL's, which no float conversion and no arithmetic mode touches: the returned value is exactly the
*> value of the argument.
*>   cite.py --check 15.67.4 "numeric value represented by argument-1"
*>   -> OK  15.67.4 1)  (Returned value rules)
*> EXPECTED OUTPUT, derived (M: MOVE to a group; C: CALL ... AS NESTED, the formal known; D: a Format-1 CALL, the formal
*> unseen; each group holds one PIC X(20) item, left-aligned and space filled to the right, 14.6.8.5):
*>   v:1 NUMVAL("0.0001234567890123") -> digits 00001234567890123 (leading zero and 15 fraction digits, 6 would cut to 000012)
*>   v:2 NUMVAL("2")                  -> digits 2                  (not 2000000)
*>   v:3 NUMVAL("-1.5")               -> digits 15                 (the operational sign is not moved)
*> N: a Format-1 CALL of a program the REPOSITORY names (a program-specifier, GR9's second regime), the formal PIC 9V9(12):
*>   NUMVAL("0.3333333333333333") -> COMPUTE without ROUNDED -> 0.333333333333, shown as the 13 digits of R = LN * 10 ** 12
*>   (0.333333000000 before the fix). Before the fix only M and C agreed; D showed 0000123 / 2000000 / 1500000.
*> PB3677N is compiled apart, into PB3677N.dll beside this program (the build step), so the program-specifier's details
*> come from the external repository (12.3.8.4 GR10 c); kb/Work PB2103: it used to be a program contained in PB3677M, which
*> no specifier can name - 12.3.8.3 SR14 - and which the specifier resolved to nothing).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3677M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM PB3677N.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 GA PIC X(20).
PROCEDURE DIVISION.
MAIN.
    MOVE FUNCTION NUMVAL("0.0001234567890123") TO G
    DISPLAY "M:1 [" GA "]"
    MOVE FUNCTION NUMVAL("2") TO G
    DISPLAY "M:2 [" GA "]"
    MOVE FUNCTION NUMVAL("-1.5") TO G
    DISPLAY "M:3 [" GA "]"
    CALL "PB3677X" AS NESTED USING BY CONTENT FUNCTION NUMVAL("0.0001234567890123")
    CALL "PB3677X" AS NESTED USING BY CONTENT FUNCTION NUMVAL("2")
    CALL "PB3677X" AS NESTED USING BY CONTENT FUNCTION NUMVAL("-1.5")
    CALL "PB3677W" USING BY CONTENT FUNCTION NUMVAL("0.0001234567890123")
    CALL "PB3677W" USING BY CONTENT FUNCTION NUMVAL("2")
    CALL "PB3677W" USING BY CONTENT FUNCTION NUMVAL("-1.5")
    CALL "PB3677N" USING BY CONTENT FUNCTION NUMVAL("0.3333333333333333")
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3677X.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(20).
PROCEDURE DIVISION USING LX.
    DISPLAY "C [" LXA "]"
    GOBACK.
END PROGRAM PB3677X.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3677W.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(20).
PROCEDURE DIVISION USING LX.
    DISPLAY "D [" LXA "]"
    GOBACK.
END PROGRAM PB3677W.
END PROGRAM PB3677M.
