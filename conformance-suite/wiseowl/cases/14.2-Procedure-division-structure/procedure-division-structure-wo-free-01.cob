*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3570_numeric_literal_group_formal_below_2002
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
*> kb/Work PB3570, the negative of pb3570_numeric_literal_group_formal: the program-prototype
*> format of CALL (the AS phrase, ISO 14.9.4.2 Format 2) is a COBOL-2002 introduction, so
*> the BY CONTENT numeric literal into a group formal that its second regime moves
*> (14.2.3 GR9) is refused at COBOL-85 by name (COBOL0900) and accepted from 2002 on.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3570N1.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3570Y" AS NESTED USING BY CONTENT -456
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3570Y.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    GOBACK.
END PROGRAM PB3570Y.
END PROGRAM PB3570N1.
*>--- test
*> id: pb3613_arithmetic_expression_group_formal_refused
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
*> kb/Work PB3613, the counterpart of pb3613_numeric_function_group_formal: a function-identifier is a MOVE sending
*> operand (ISO 14.9.25.4 GR1), but an ARITHMETIC EXPRESSION is not, so BY CONTENT (CNT + 1) opposite a group formal
*> fails 14.8.2.2 rule 2 ("the same as for a MOVE statement with the argument as the sending operand"):
*>   cite.py --check 14.8.2.2 "If the argument is passed by content, the conformance rules are the same as for a MOVE statement"
*>   -> OK  14.8.2.2 2)  (Group items)
*> It stays refused (COBOL1688) while FUNCTION LENGTH of a variable-length group, which the binder lowers to the
*> same arithmetic tree, is accepted: BoundComputedOperand.FunctionValue tells the two apart.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3613AE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CNT PIC 9 VALUE 3.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3613AX" AS NESTED USING BY CONTENT (CNT + 1)
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3613AX.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    GOBACK.
END PROGRAM PB3613AX.
END PROGRAM PB3613AE.
*>--- test
*> id: pb3613_numeric_function_group_formal_below_2002
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
*> kb/Work PB3613, the negative of pb3613_numeric_function_group_formal: the program-prototype
*> format of CALL (the AS phrase, ISO 14.9.4.2 Format 2) is a COBOL-2002 introduction, so
*> the BY CONTENT numeric function value into a group formal that its second regime moves
*> (14.2.3 GR9) is refused at COBOL-85 by name (COBOL0900) and accepted from 2002 on.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3613N1.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S99 VALUE -15.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3613Y" AS NESTED USING BY CONTENT FUNCTION MIN(N 3)
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3613Y.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    GOBACK.
END PROGRAM PB3613Y.
END PROGRAM PB3613N1.
*>--- test
*> id: pb3677_format1_sdidi_expression_below_2014
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
      *> kb/Work PB3677, the negative of pb3677_format1_sdidi_expression: ARITHMETIC IS STANDARD-DECIMAL, which makes the
      *> argument expression an SDIDI value, is a COBOL-2014 introduction (OPTIONS paragraph, ISO 11.9), so it is refused at
      *> COBOL-2002 and COBOL-85 by name (COBOL0900) and accepted from 2014 on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3677BM.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "N"
           STOP RUN.
       END PROGRAM PB3677BM.
*>--- test
*> id: pb3677_format1_sdidi_function_value_below_2002
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
*> kb/Work PB3677, the negative of pb3677_format1_sdidi_function_value: the REPOSITORY PROGRAM entry that makes
*> a Format-1 CALL's callee a program the activating element has a program-specifier for (ISO 14.2.3 GR9, second
*> regime: the numeric formal is filled by a COMPUTE) is a COBOL-2002 introduction, so it is refused at COBOL-85
*> by name (COBOL0900) and accepted from 2002 on.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3677N1.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM PB3677Y.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3677Y" USING BY CONTENT FUNCTION NUMVAL("0.3333333333333333")
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3677Y.
DATA DIVISION.
LINKAGE SECTION.
01 LN PIC 9V9(12).
PROCEDURE DIVISION USING LN.
    EXIT PROGRAM.
END PROGRAM PB3677Y.
END PROGRAM PB3677N1.
*>--- test
*> id: pb3678_numeric_constant_by_content_moved_formal
*> rules: [GR-14.2.3-9]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3678 review R1-1: a SOLE numeric constant-name is literal-1 (13.10.4 GR1, "as if literal-1 ... were written
*> where constant-name-1 is written"), so BY CONTENT K crosses exactly as the written literal 42 does and conforms to a
*> non-numeric elementary formal through the MOVE rule (14.8.2.2 rule 2):
*>   cite.py --check 13.10.4 "constant-name"
*>   -> OK  13.10.4 1)  (General rules)
*>   cite.py --check 14.8.2.2 "the conformance rules are the same as for a MOVE statement"
*>   -> OK  14.8.2.2 2)  (Group items)
*> The PB3678 change binds what carries an operator, a sign or enclosing parentheses as an arithmetic expression; the
*> sole constant-name is none of those and must stay the literal. The two calls must show the same value.
*> EXPECTED OUTPUT, derived: K = 42 and the written literal 42 are the same literal, so both calls display the same
*> line, the integer 42 moved left-justified into the PIC X(4) formal: [42  ]
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K CONSTANT AS 42.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3678FX" AS NESTED USING BY CONTENT K
    CALL "PB3678FX" AS NESTED USING BY CONTENT 42
    GOBACK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678FX.
DATA DIVISION.
LINKAGE SECTION.
01 LY PIC X(4).
PROCEDURE DIVISION USING LY.
    DISPLAY "[" LY "]"
    GOBACK.
END PROGRAM PB3678FX.
END PROGRAM PB3678F.
*>--- test
*> id: pb3678_parenthesized_function_group_formal_refused
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
*> kb/Work PB3678, the parenthesized twin of pb3613_numeric_function_group_formal. A function-identifier written
*> bare is an identifier (14.9.4.4 GR8), a MOVE sending operand, so FUNCTION MIN(N 3) opposite a group formal conforms.
*> Enclosed in parentheses it is no longer "merely a single identifier or literal":
*>   cite.py --check 14.9.4.4 "An argument that consists merely of a single identifier or literal is regarded as an identifier or literal rather than an arithmetic or boolean expression"
*>   -> OK  14.9.4.4 8)  (General rules)
*> it is an ARITHMETIC EXPRESSION (8.8.1.1), which is no MOVE sender, so 14.8.2.2 rule 2 refuses it opposite a group:
*>   cite.py --check 14.8.2.2 "If the argument is passed by content, the conformance rules are the same as for a MOVE statement"
*>   -> OK  14.8.2.2 2)  (Group items)
*> It was accepted (storing 15) because the expression binder drops the parentheses and the tree is the sole call's own;
*> FUNCTION LENGTH of a variable-length group, lowered to a different tree, was refused
*> (pb3678_parenthesized_length_group_formal_refused): the answer no longer depends on the tree.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S99 VALUE -15.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3678AX" AS NESTED USING BY CONTENT (FUNCTION MIN(N 3))
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678AX.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    GOBACK.
END PROGRAM PB3678AX.
END PROGRAM PB3678A.
*>--- test
*> id: pb3678_parenthesized_function_numeric_formal
*> rules: [GR-14.2.3-9]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3678: the parenthesized function is an arithmetic expression, which a NUMERIC formal accepts - 14.8.2.3.3
*> rule 2 a), "If the formal parameter is numeric, the conformance rules are the same as for a COMPUTE statement with
*> the argument as the sending operand":
*>   cite.py --check 14.8.2.3.3 "the conformance rules are the same as for a COMPUTE statement"
*>   -> OK  14.8.2.3.3 2) a)  (Elementary items passed by content or by value)
*> Only the group formal refuses it (pb3678_parenthesized_function_group_formal_refused); the elementary one is
*> computed from its value. N = -15, CNT = 3, VG = 2 + CNT = 5 characters.
*> EXPECTED OUTPUT, derived:
*>   (FUNCTION MAX(N 3))     -> 3 -> formal PIC 99 -> [03]
*>   (FUNCTION LENGTH(VG))   -> 5 -> formal PIC 99 -> [05]
*>   (FUNCTION MAX(N 3) + 0) -> 3 -> formal PIC 99 -> [03]
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678D.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. FUNCTION ALL INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S99 VALUE -15.
01 CNT PIC 9 VALUE 3.
01 VG.
   05 VH PIC X(2).
   05 VT PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3678DX" AS NESTED USING BY CONTENT (FUNCTION MAX(N 3))
    CALL "PB3678DX" AS NESTED USING BY CONTENT (FUNCTION LENGTH(VG))
    CALL "PB3678DX" AS NESTED USING BY CONTENT (FUNCTION MAX(N 3) + 0)
    GOBACK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678DX.
DATA DIVISION.
LINKAGE SECTION.
01 LX PIC 99.
PROCEDURE DIVISION USING LX.
    DISPLAY "[" LX "]"
    GOBACK.
END PROGRAM PB3678DX.
END PROGRAM PB3678D.
*>--- test
*> id: pb3678_parenthesized_function_numeric_formal_below_2002
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
*> kb/Work PB3678, the negative of pb3678_parenthesized_function_numeric_formal: the program-prototype format of
*> CALL (the AS phrase, ISO 14.9.4.2 Format 2) is a COBOL-2002 introduction, so it is refused at COBOL-85 by name
*> (COBOL0900) and accepted from 2002 on.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678E.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S99 VALUE -15.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3678EX" AS NESTED USING BY CONTENT (FUNCTION MAX(N 3))
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678EX.
DATA DIVISION.
LINKAGE SECTION.
01 LX PIC 99.
PROCEDURE DIVISION USING LX.
    GOBACK.
END PROGRAM PB3678EX.
END PROGRAM PB3678E.
*>--- test
*> id: pb3678_parenthesized_item_group_formal_refused
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
*> kb/Work PB3678, the data-item sibling of pb3678_parenthesized_function_group_formal_refused: (N) is an arithmetic
*> expression, not "merely a single identifier" (14.9.4.4 GR8), and the expression binder drops the parentheses, so the
*> CALL used to take it for the item N and send N's storage image into the group formal. 14.8.2.2 rule 2 asks the
*> question of a MOVE with the argument as the sending operand, and an arithmetic expression is none (the INVOKE lane
*> already refused the same argument); a bare N conforms.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S99 VALUE -15.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3678CX" AS NESTED USING BY CONTENT (N)
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678CX.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    GOBACK.
END PROGRAM PB3678CX.
END PROGRAM PB3678C.
*>--- test
*> id: pb3678_parenthesized_length_group_formal_refused
*> rules: [GR-14.2.3-9]
*> portable: unverified
*>---
*> kb/Work PB3678, the other tree of pb3678_parenthesized_function_group_formal_refused: FUNCTION LENGTH of a
*> variable-length group lowers to an arithmetic sum, and bare it is a function-identifier and a MOVE sender
*> (pb3613_numeric_function_group_formal). Enclosed in parentheses it is an arithmetic expression (14.9.4.4 GR8:
*> only an argument that "consists merely of a single identifier or literal" is regarded as an identifier), no MOVE
*> sender, so 14.8.2.2 rule 2 refuses it opposite a group formal - the same verdict as the parenthesized MIN, whatever
*> the tree.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. FUNCTION ALL INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CNT PIC 9 VALUE 3.
01 VG.
   05 VH PIC X(2).
   05 VT PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3678BX" AS NESTED USING BY CONTENT (FUNCTION LENGTH(VG))
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3678BX.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(5).
PROCEDURE DIVISION USING LX.
    GOBACK.
END PROGRAM PB3678BX.
END PROGRAM PB3678B.
*>--- test
*> id: pb3969_format1_numeric_function_value
*> rules: [GR-14.2.3-9]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> Accepted from 2002 only: X3.23-1985 Amendment 1 says of the CALL statement "Identifier-2 must not be a function-identifier."
*> (1985 X 5.2.3 SR4; kb/Work PB5129), so at 85 each CALL below is refused (COBOL0900, call-function-identifier-argument-2002).
*> kb/Work PB3969, docs/CONFORMANCE.md D-B4: A NUMERIC FUNCTION'S VALUE REACHES A FORMAL AS ITS VALUE, NOT AS THE LEADING POSITIONS OF A
*> WIDE CONTAINER. A Format-1 CALL cannot see the formal, and ISO 14.2.3 GR9's first regime moves a BY CONTENT argument into a
*> record the length of the argument "without conversion":
*>   cite.py --check 14.2.3 "That argument is moved to this allocated record without conversion"
*>   -> OK  14.2.3 9)  (General rules)
*> but a function's returned value has no representation to move: it is "a returned value in a temporary elementary data item"
*> (15.4) whose "characteristics and representation" are implementor-defined under native arithmetic:
*>   cite.py --check 15.4.1 "When native arithmetic is in effect, the characteristics and representation of the returned value are defined by the implementor"
*>   -> OK  15.4.1  (Numeric and integer functions)
*> so the compiler's choice (D-B4) is that the value is the sender and the formal's description the receiver, which is what the
*> second regime states for a numeric formal, a COMPUTE without ROUNDED:
*>   cite.py --check 14.2.3 "if the formal parameter is numeric, a COMPUTE statement without the ROUNDED phrase"
*>   -> OK  14.2.3 9)  (General rules)
*> Before the fix the callee's DISPLAY formal read the first positions of the value's 38-digit container: FUNCTION MAX(W 0)
*> with W = 1.25 showed +0.00 in a PIC S9V99 formal, a COMP formal showed garbage, and a PIC X formal showed 00000.
*> EXPECTED OUTPUT, derived (W PIC S9V99 = 1.25, N PIC S9V99 = -1.25):
*>   A  MAX(W 0) = 1.25 into PIC S9V99                    -> +1.25
*>   A  INTEGER(W) = 1 into PIC S9V99                     -> +1.00
*>   A  MIN(N 0) = -1.25 into PIC S9V99                   -> -1.25
*>   B  MAX(W 0) into PIC 9(3)V99 (unsigned, wider)       -> 001.25
*>   C  MAX(W 0) into PIC S9(4)V99 COMP                   -> +0001.25
*>   D  INTEGER(W) = 1 into PIC X(5): the MOVE of an integer function value, left-aligned and space filled (14.6.8.5)  -> 1 plus four spaces
*>   M  MOVE FUNCTION INTEGER(W) TO X5, the same record the CALL's formal holds -> 1 plus four spaces
*>   E  LENGTH(W2) = 5 (W2 is PIC S9(3)V99, 5 positions) into PIC 9(4): a function the binder FOLDS to a literal is still a
*>      returned value (15.4.1) and lands as a COMPUTE into the formal -> 0005 (review R1-1: it reached the formal as the
*>      literal's one-digit image, "5   ", invalid numeric content)
*>   E  LENGTH(X3) = 3 into PIC 9(4)                      -> 0003
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3969M.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC S9V99 VALUE 1.25.
01 N PIC S9V99 VALUE -1.25.
01 X5 PIC X(5).
01 W2 PIC S9(3)V99 VALUE 0.
01 X3 PIC X(3) VALUE "ABC".
PROCEDURE DIVISION.
MAIN.
    CALL "PB3969A" USING BY CONTENT FUNCTION MAX(W 0)
    CALL "PB3969A" USING BY CONTENT FUNCTION INTEGER(W)
    CALL "PB3969A" USING BY CONTENT FUNCTION MIN(N 0)
    CALL "PB3969B" USING BY CONTENT FUNCTION MAX(W 0)
    CALL "PB3969C" USING BY CONTENT FUNCTION MAX(W 0)
    CALL "PB3969D" USING BY CONTENT FUNCTION INTEGER(W)
    CALL "PB3969E" USING BY CONTENT FUNCTION LENGTH(W2)
    CALL "PB3969E" USING BY CONTENT FUNCTION LENGTH(X3)
    MOVE FUNCTION INTEGER(W) TO X5
    DISPLAY "M [" X5 "]"
    GOBACK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3969A.
DATA DIVISION.
LINKAGE SECTION.
01 LF PIC S9V99.
PROCEDURE DIVISION USING LF.
    PB4305-LEAD.
    DISPLAY "A [" LF "]"
    EXIT PROGRAM.
END PROGRAM PB3969A.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3969B.
DATA DIVISION.
LINKAGE SECTION.
01 LF PIC 9(3)V99.
PROCEDURE DIVISION USING LF.
    PB4305-LEAD.
    DISPLAY "B [" LF "]"
    EXIT PROGRAM.
END PROGRAM PB3969B.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3969C.
DATA DIVISION.
LINKAGE SECTION.
01 LF PIC S9(4)V99 COMP.
PROCEDURE DIVISION USING LF.
    PB4305-LEAD.
    DISPLAY "C [" LF "]"
    EXIT PROGRAM.
END PROGRAM PB3969C.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3969D.
DATA DIVISION.
LINKAGE SECTION.
01 LF PIC X(5).
PROCEDURE DIVISION USING LF.
    PB4305-LEAD.
    DISPLAY "D [" LF "]"
    EXIT PROGRAM.
END PROGRAM PB3969D.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3969E.
DATA DIVISION.
LINKAGE SECTION.
01 LF PIC 9(4).
PROCEDURE DIVISION USING LF.
    PB4305-LEAD.
    DISPLAY "E [" LF "]"
    EXIT PROGRAM.
END PROGRAM PB3969E.
END PROGRAM PB3969M.
