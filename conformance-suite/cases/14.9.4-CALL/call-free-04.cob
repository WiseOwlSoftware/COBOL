*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3760_parenthesized_literal_group_formal_refused
*> rules: [GR-14.9.4.4-8]
*> portable: unverified
*>---
*> kb/Work PB3760. (3) is an arithmetic expression, not "merely ... a single identifier or literal":
*>   cite.py --check 14.9.4.4 "An argument that consists merely of a single identifier or literal is regarded as an identifier or literal rather than an arithmetic or boolean expression"
*>   -> OK  14.9.4.4 8)  (General rules)
*>   cite.py --check 8.8.1.1 "an arithmetic expression enclosed in parentheses"
*>   -> OK  8.8.1.1  (General)
*> Opposite a group formal, BY CONTENT asks the MOVE question with the argument as the sending operand:
*>   cite.py --check 14.8.2.2 "If the argument is passed by content, the conformance rules are the same as for a MOVE statement with the argument as the sending operand"
*>   -> OK  14.8.2.2 2)  (Group items)
*> and an arithmetic expression is no MOVE sender, so the CALL is refused (COBOL1688), as (N) and (N + 1) are
*> (kb/Work PB3678). BY CONTENT 3 and BY CONTENT -3 conform (a literal is a MOVE sender; its sign is part of it,
*> 8.3.3.3.2 rule 2), which pb3570_numeric_literal_group_formal witnesses. The expression binder drops grouping
*> parentheses, so the argument used to be taken for the literal 3 and the group formal stored it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760A.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3760AX" AS NESTED USING BY CONTENT (3)
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760AX.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(6).
PROCEDURE DIVISION USING LX.
    GOBACK.
END PROGRAM PB3760AX.
END PROGRAM PB3760A.
*>--- test
*> id: pb3760_literal_and_expression_arguments_below_2002
*> rules: [GR-14.9.4.4-8, GR-14.9.4.4-9]
*> portable: unverified
*>---
*> kb/Work PB3760, the negative of pb3760_literal_and_expression_arguments: the program-prototype format of CALL
*> (the AS phrase, ISO 14.9.4.2 Format 2) and its BY VALUE phrase are COBOL-2002 introductions, so the program is
*> refused at COBOL-85 by name (COBOL0900) and accepted from 2002 on.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760E.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3760EV" AS NESTED USING BY VALUE (3)
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760EV.
DATA DIVISION.
LINKAGE SECTION.
01 LV PIC S9V9(4) BINARY.
PROCEDURE DIVISION USING BY VALUE LV.
    GOBACK.
END PROGRAM PB3760EV.
END PROGRAM PB3760E.
*>--- test
*> id: pb613-bare-literal-by-value-formal
*> rules: [GR-14.9.4.4-8, GR-14.9.4.4-9]
*> portable: unverified
*>---
      *> kb/Work PB613 / PB3101 - the keyword-less "AB" reaches a boolean node on the LATER argument's
      *> B-AND, and 14.9.4.4 GR8 makes it literal-2 all the same. Its formal X is BY VALUE, so GR9 b)
      *> assumes BY VALUE, and 14.9.4.3 SR23 then requires a numeric literal: refused, naming SR23. The
      *> boolean arm used to hand the literal its mode without asking SR23.
      *> cite.py --check 14.9.4.3 "If literal-2 or its corresponding formal parameter is specified with the
      *>   BY VALUE phrase, literal-2 shall be a numeric literal" -> OK 14.9.4.3 23)
      *> cite.py --check 14.9.4.4 "When the BY VALUE phrase is specified or implied for the corresponding
      *>   formal parameter, BY VALUE is assumed" -> OK 14.9.4.4 9) b)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N613V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
           CALL "S613W" AS NESTED USING "AB" B1 B-AND B2
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S613W.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4) BINARY.
       01 Y PIC 1(4).
       PROCEDURE DIVISION USING BY VALUE X BY REFERENCE Y.
           DISPLAY "X=" X " Y=" Y
           GOBACK.
       END PROGRAM S613W.
       END PROGRAM N613V.
*>--- test
*> id: pb3760_grouped_argument_before_boolean_argument
*> rules: [GR-14.9.4.4-8, GR-14.9.4.4-9, GR-14.9.23.4-4, GR-14.9.23.4-6]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3760 review R1-1. A parenthesized argument is an arithmetic expression whatever a LATER argument holds:
*>   cite.py --check 14.9.4.4 "An argument that consists merely of a single identifier or literal is regarded as an identifier or literal rather than an arithmetic or boolean expression"
*>   -> OK  14.9.4.4 8)  (General rules); INVOKE's 14.9.23.4 4) is the same sentence
*>   cite.py --check 8.8.1.1 "an arithmetic expression enclosed in parentheses" -> OK  8.8.1.1
*> so (N) and ((N)) are not identifier-2, never meet syntax rule 3, and are passed BY CONTENT:
*>   cite.py --check 14.9.4.4 "if the argument does not meet the requirements of Syntax rule 3, BY CONTENT is assumed"
*>   -> OK  14.9.4.4 9) a) 2.
*>   cite.py --check 14.9.23.4 "if the argument does not meet the requirements of Syntax rules 9 and 10, BY CONTENT is assumed"
*>   -> OK  14.9.23.4 6) a) 2.
*> The callee's MOVE 77 into its formal therefore never reaches N, which stays 05. The bare N is identifier-2, meets
*> syntax rule 3 and is passed BY REFERENCE (9) a) 1.), so that callee's store does reach N (77). Each argument list
*> ends in B1V B-AND B2V, whose B-AND sends the parser's boolean look-ahead over the WHOLE statement, so the first
*> argument is parsed in a boolean-expression node: the grouping parentheses there were unwrapped, (N) was taken for
*> the identifier N and passed BY REFERENCE, and N became 77.
*>   C:1  CALL USING (N) B1V B-AND B2V             -> N [05], N AFTER 05
*>   C:2  CALL USING ((N)) B1V B-AND B2V           -> N [05], N AFTER 05
*>   C:3  CALL USING N B1V B-AND B2V               -> N [05], N AFTER 77
*>   I:1  INVOKE USING (N) B1V B-AND B2V           -> M [05], N AFTER 05
*>   I:2  INVOKE USING N B1V B-AND B2V             -> M [05], N AFTER 77
IDENTIFICATION DIVISION.
CLASS-ID. PB3760GK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE CLASS PB3760GK.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MN.
DATA DIVISION.
LINKAGE SECTION.
01 LN PIC 99.
01 LB PIC 1(4) USAGE BIT.
PROCEDURE DIVISION USING LN LB.
    DISPLAY "M [" LN "]"
    MOVE 77 TO LN
    GOBACK.
END METHOD MN.
END OBJECT.
END CLASS PB3760GK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760G.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB3760GK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE PB3760GK.
01 N PIC 99 VALUE 5.
01 B1V PIC 1(4) USAGE BIT VALUE B"1010".
01 B2V PIC 1(4) USAGE BIT VALUE B"0110".
PROCEDURE DIVISION.
MAIN.
    CALL "PB3760GX" AS NESTED USING (N) B1V B-AND B2V
    DISPLAY "N AFTER " N
    CALL "PB3760GX" AS NESTED USING ((N)) B1V B-AND B2V
    DISPLAY "N AFTER " N
    CALL "PB3760GX" AS NESTED USING N B1V B-AND B2V
    DISPLAY "N AFTER " N
    MOVE 5 TO N
    INVOKE PB3760GK "NEW" RETURNING O
    INVOKE O "MN" USING (N) B1V B-AND B2V
    DISPLAY "N AFTER " N
    INVOKE O "MN" USING N B1V B-AND B2V
    DISPLAY "N AFTER " N
    GOBACK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760GX.
DATA DIVISION.
LINKAGE SECTION.
01 LN PIC 99.
01 LB PIC 1(4) USAGE BIT.
PROCEDURE DIVISION USING LN LB.
    DISPLAY "N [" LN "]"
    MOVE 77 TO LN
    GOBACK.
END PROGRAM PB3760GX.
END PROGRAM PB3760G.
*>--- test
*> id: pb3760_literal_and_expression_arguments
*> rules: [GR-14.9.4.4-8, GR-14.9.4.4-9, GR-8.4.3.2.4-5]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3760: every lane tells a written literal from a parenthesized one by what was WRITTEN, and an
*> arithmetic expression is accepted wherever a numeric formal takes one. Opposite a numeric formal BY CONTENT or
*> BY VALUE the argument is a COMPUTE sender either way:
*>   cite.py --check 14.8.2.3.3 "the conformance rules are the same as for a COMPUTE statement"
*>   -> OK  14.8.2.3.3 2) a)  (Elementary items passed by content or by value)
*> so the values below are the arguments' values; only a group formal refuses the expression
*> (pb3760_parenthesized_literal_group_formal_refused and its INVOKE and function siblings).
*>   V:1  BY VALUE -1.5E-3: ONE floating-point literal, its sign the leftmost character (8.3.3.3.2 rule 2;
*>        cite.py --check 8.3.3.3.2 "If a sign is used, it shall appear as the leftmost character of the literal"
*>        -> OK), into PIC S9V9(4) BINARY                                               -> V -0.0015
*>   V:2  BY VALUE (3): an expression, its value 3                                      -> V  3.0000
*>   V:3  keyword-less (7), the formal BY VALUE: GR9 b) assumes BY VALUE
*>        (cite.py --check 14.9.4.4 "When the BY VALUE phrase is specified or implied for the corresponding formal parameter, BY VALUE is assumed"
*>        -> OK  14.9.4.4 9) b)); it used to be taken BY CONTENT and refused COBOL1687 -> V  7.0000
*>   V:4  BY VALUE - 5: the sign is separated, so a unary minus applied to 5           -> V -5.0000
*>   C:1  BY CONTENT (3) into PIC 9                                                     -> C 3
*>   F:1  FUNCTION PB3760DF((3)): an arithmetic expression, so BY CONTENT (8.4.3.2.4 GR5 b),
*>        cite.py --check 8.4.3.2.4 "argument-1 is a literal, an arithmetic expression" -> OK  8.4.3.2.4 5))
*>        into PIC 9                                                                    -> F 3
*> The BY VALUE formal's value is shown through a numeric-edited item (PIC -9.9999), whose sign position is a
*> space for a positive value.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB3760DF.
DATA DIVISION.
LINKAGE SECTION.
01 LF PIC 9.
01 LR PIC 9.
PROCEDURE DIVISION USING LF RETURNING LR.
    DISPLAY "F " LF
    MOVE 1 TO LR
    GOBACK.
END FUNCTION PB3760DF.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760D.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB3760DF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R PIC 9.
PROCEDURE DIVISION.
MAIN.
    CALL "PB3760DV" AS NESTED USING BY VALUE -1.5E-3
    CALL "PB3760DV" AS NESTED USING BY VALUE (3)
    CALL "PB3760DV" AS NESTED USING (7)
    CALL "PB3760DV" AS NESTED USING BY VALUE - 5
    CALL "PB3760DC" AS NESTED USING BY CONTENT (3)
    MOVE FUNCTION PB3760DF((3)) TO R
    GOBACK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760DV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC -9.9999.
LINKAGE SECTION.
01 LV PIC S9V9(4) BINARY.
PROCEDURE DIVISION USING BY VALUE LV.
    MOVE LV TO E
    DISPLAY "V " E
    GOBACK.
END PROGRAM PB3760DV.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760DC.
DATA DIVISION.
LINKAGE SECTION.
01 LC PIC 9.
PROCEDURE DIVISION USING LC.
    DISPLAY "C " LC
    GOBACK.
END PROGRAM PB3760DC.
END PROGRAM PB3760D.
*>--- test
*> id: pb3227_format2_keywordless_85
*> rules: [GR-14.9.4.4-9]
*> portable: unverified
*>---
      *> kb/Work PB3227, the edition below pb3227_format2_keywordless_shares_storage. ISO 14.9.4.4 GR9 decides a
      *> keyword-less argument of a Format-2 CALL from its corresponding formal; COBOL-85 has one CALL format, with
      *> neither the AS phrase nor BY VALUE, so the program that leg 1 of that test writes is refused at 85
      *> by the construct it lacks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227M85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) BINARY VALUE 7.
       01 NUM PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
           CALL "PB3227V85" AS NESTED USING BY VALUE N NUM NUM
           DISPLAY "AFTER 1: " NUM
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227V85.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4) BINARY.
       01 A PIC 9(4).
       01 AX REDEFINES A PIC X(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE V BY REFERENCE A B.
           MOVE "5678" TO AX
           DISPLAY "B 1: " B
           GOBACK.
       END PROGRAM PB3227V85.
       END PROGRAM PB3227M85.
*>--- test
*> id: pb132-call-target-category
*> rules: [SR-14.9.4.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR1: identifier-1 shall be defined as an alphanumeric, national, or program-pointer
      *> data item. A numeric target fell through to a garbage name-string read at RUN time (kb/Work PB132).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N9 PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN.
           CALL N9
           STOP RUN.
*>--- test
*> id: pb132_dynamic_call_target
*> rules: [SR-14.9.4.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB132 - ISO 14.9.4.3 SR1's LEGAL side + 14.9.4.4 GR3b: identifier-1 is an alphanumeric
      *> data item and the activated program is the one whose name is its VALUE at execution time. The
      *> COBOL1681 screen must admit this (its job is the numeric/boolean/index targets only).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132DY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-PGM PIC X(8) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "PB132DS" TO W-PGM
           CALL W-PGM
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132DS.
       PROCEDURE DIVISION.
       P.
           DISPLAY "DYN=OK"
           GOBACK.
       END PROGRAM PB132DS.
       END PROGRAM PB132DY.
*>--- test
*> id: pb3355-call-target-alphanumeric-edited
*> rules: [SR-14.9.4.3-1]
*> portable: unverified
*>---
      *> kb/Work PB3355 - ISO 14.9.4.3 SR1: "Identifier-1 shall be defined as an alphanumeric, national, or
      *> program-pointer data item" (cite.py --check 14.9.4.3 "Identifier-1 shall be defined as an alphanumeric,
      *> national, or program-pointer data item" -> OK). 8.5.2.1: "Use of the name of a data class or data category in
      *> the rules of COBOL refers to the category unless class is specifically indicated" (cite.py --check -> OK), and
      *> SR1 names no class, so the rule admits the CATEGORY alphanumeric; Table 2 lists alphanumeric-edited as a
      *> category of its own (class alphanumeric, category alphanumeric-edited). W-EDITED is of category
      *> alphanumeric-edited and is refused (COBOL1681), exactly as ASSIGN USING (12.4.5.2 SR7: "Data-name-1 shall
      *> reference an alphanumeric data item") and the record keys refuse it (kb/Work PB850).
      *> Why this can fail: the screen asked the class lattice, where alphanumeric-edited answers class alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355CALL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-EDITED PIC XXBXXXXX VALUE "PB 355SB".
       PROCEDURE DIVISION.
       MAIN.
           CALL W-EDITED
           STOP RUN.
*>--- test
*> id: pb3355-call-target-strong-group
*> rules: [SR-14.9.4.3-1]
*> portable: unverified
*>---
      *> kb/Work PB3355 - ISO 14.9.4.3 SR1: "Identifier-1 shall be defined as an alphanumeric, national, or
      *> program-pointer data item" (cite.py --check 14.9.4.3 "Identifier-1 shall be defined as an alphanumeric,
      *> national, or program-pointer data item" -> OK). The rule names a CATEGORY (8.5.2.1: "Use of the name of a
      *> data class or data category in the rules of COBOL refers to the category unless class is specifically
      *> indicated" -> OK) and "Both the class and the category of a strongly-typed group item are the type-name
      *> specified in the TYPE clause" (8.5.2.1 -> OK), so the strongly-typed group V is not an alphanumeric data item
      *> and CALL V is refused (COBOL1681). 15.3 item 2 treats a strong group as alphanumeric for a function
      *> ARGUMENT only.
      *> Why this can fail: the class lattice answers alphanumeric for a strongly-typed group, so a screen that asked
      *> it accepted the group and read its character image as a program-name at run time.
      *> The accepted side is pb3355_call_cancel_group_targets (an alphanumeric group is a legal target).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355CALL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 F1 PIC X(8).
       01 V TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "PB3355SB" TO F1 OF V
           CALL V
           STOP RUN.
*>--- test
*> id: pb3355_call_cancel_group_targets
*> rules: [SR-14.9.4.3-1, SR-14.9.5.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3355 - the LEGAL side of ISO 14.9.4.3 SR1 and 14.9.5.3 SR1 ("Identifier-1 shall be defined as an
      *> alphanumeric ... data item", cite.py --check 14.9.5.3 "Identifier-1 shall be defined as an alphanumeric or
      *> national data item" -> OK). 8.5.2.1: "an alphanumeric group item has class and category alphanumeric"
      *> (cite.py --check 8.5.2.1 "an alphanumeric group item has class and category alphanumeric" -> OK), so a plain
      *> group whose content is the program-name is a legal target of CALL and of CANCEL: CALL activates the program the
      *> group's characters name (14.9.4.4 GR3 b), and CANCEL of the same group makes the next CALL start it afresh.
      *> Why this can fail: the category screen the strongly-typed-group refusals pb3355-call-target-strong-group and
      *> pb3355-cancel-target-strong-group rest on must still admit an alphanumeric group; a screen that refused
      *> every group (a group has no PICTURE) fails here.
      *> Expected: the called program counts its activations in WORKING-STORAGE, and 14.9.5.4 GR3 (cite.py --check
      *> 14.9.5.4 "If the program referenced by a successfully executed CANCEL statement in a run unit is
      *> subsequently called in that run unit, that program is in its initial state" -> OK) puts it in its initial
      *> state after the CANCEL, so both CALLs print COUNT=1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355GRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TARGET-GROUP.
          05 NAME-PART PIC X(8) VALUE "PB3355CT".
       PROCEDURE DIVISION.
       MAIN.
           CALL TARGET-GROUP
           CANCEL TARGET-GROUP
           CALL TARGET-GROUP
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3355CT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ACTIVATIONS PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P.
           ADD 1 TO ACTIVATIONS
           DISPLAY "COUNT=" ACTIVATIONS
           GOBACK.
       END PROGRAM PB3355CT.
       END PROGRAM PB3355GRP.
*>--- test
*> id: pb132-call-byref-object-ref
*> rules: [SR-14.9.4.3-10]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR10's THIRD kind: a data item of class OBJECT shall not pass BY REFERENCE in a
      *> Format-1 CALL (the pointer and strongly-typed kinds are pinned by their own fixtures; one switch).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N13.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE CBASE.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING OREF
           STOP RUN.
       IDENTIFICATION DIVISION.
       CLASS-ID. CBASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CBASE.
