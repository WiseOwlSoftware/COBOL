*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb962_returning_content_transfer
*> rules: [GR-14.9.4.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB962 - A RETURNING ITEM DELIVERS ITS CONTENT, NOT A RE-PARSED VALUE.
      *>
      *> 14.6.5: "The result of the execution of a program, function, or method that specifies a RETURNING
      *> phrase in its procedure division header, is the content of the data item referenced by that
      *> RETURNING phrase", and "the result is placed in the data item referenced by that RETURNING phrase of
      *> that activating statement". 14.8.3.3: a conforming receiver has "the same ALIGN, BLANK WHEN ZERO,
      *> DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses" - every pair below is identically
      *> described, so each delivery is a content transfer under ONE description.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   D1 - P962S's returning item holds three SPACES (written through its REDEFINES). They are its
      *>        content, and the redefined receiver RSP takes them as they stand. This used to ABORT the run
      *>        unit with EC-PROGRAM-ARG-MISMATCH: the character result was re-parsed as a number.
      *>   D2 - P962N returns -12.5 in PIC S9(3)V9 (native storage in the callee). The receiver RIM is held as
      *>        its character image (it is redefined), and its image is 012N: digits 0125 with the negative
      *>        sign over-punched into the last digit (5 -> N, DOC-A.1-177's default convention). It used to
      *>        arrive as 012E (+12.5): the delivery wrote the value's C# text "-125", which dropped the sign.
      *>   D3 - the same result into a natively held receiver of the same description: 012N (the control).
      *>   D4 - P962P returns 12345 in PIC 9(5) COMP-3 whose storage is its character image (redefined); the
      *>        receiver RP has the same description and receives the same value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RSP PIC 9(3) VALUE 999.
       01 RSPX REDEFINES RSP PIC X(3).
       01 RIM PIC S9(3)V9 VALUE 999.
       01 RIMX REDEFINES RIM PIC X(4).
       01 RN PIC S9(3)V9 VALUE 999.
       01 RP PIC 9(5) COMP-3 VALUE 1.
       PROCEDURE DIVISION.
           CALL "P962S" RETURNING RSP
           DISPLAY "D1 [" RSPX "]"
           CALL "P962N" RETURNING RIM
           DISPLAY "D2 [" RIMX "]"
           CALL "P962N" RETURNING RN
           DISPLAY "D3 [" RN "]"
           CALL "P962P" RETURNING RP
           DISPLAY "D4 [" RP "]"
           GOBACK.
       END PROGRAM P962M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       01 RX REDEFINES R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE SPACES TO RX
           GOBACK.
       END PROGRAM P962S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC S9(3)V9.
       PROCEDURE DIVISION RETURNING R.
           MOVE -12.5 TO R
           GOBACK.
       END PROGRAM P962N.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(5) COMP-3.
       01 RX REDEFINES R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE 12345 TO R
           GOBACK.
       END PROGRAM P962P.
*>--- test
*> id: pb130-call-by-value-format1
*> rules: [GR-14.9.4.4-5, FMT-14.9.4.2]
*> portable: unverified
*>---
      *> ISO 14.9.4.2 Format 1's USING brace prints BY REFERENCE and BY CONTENT only (the repaired figure
      *> notes' required-word list has no VALUE; SR21-SR23 sit under Format 2). The old binder accepted
      *> BY VALUE without the AS phrase and passed a GR5-impossible mode (kb/Work PB130).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB130NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           CALL "X" USING BY VALUE N
           STOP RUN.
*>--- test
*> id: pb3227_format2_keywordless_shares_storage
*> rules: [GR-14.9.4.4-5, GR-14.9.4.4-8, GR-14.9.4.4-9, GR-14.2.3-8]
*> accept: [2002, 2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB3227. ISO 14.9.4.4 GR5 ("Both the BY CONTENT and BY REFERENCE phrases are transitive across the
      *> parameters that follow them") is printed under FORMAT 1. In Format 2, GR9 decides an argument written without
      *> BY REFERENCE, BY CONTENT or BY VALUE from its CORRESPONDING FORMAL: a) 1. BY REFERENCE when the formal is BY
      *> REFERENCE and the argument meets SR3, whatever phrase an earlier argument wrote. 14.2.3 GR8: "If the argument is
      *> passed by reference, the activated runtime element operates as if the formal parameter occupies the same storage
      *> area as the argument." So when NUM is passed twice BY REFERENCE, to A (redefined by AX) and to B, a store through
      *> AX is B's value at once: each callee displays B: 5678, and the caller's NUM is 5678 after each CALL.
      *> Why each leg can fail: the storage claim that keeps a by-reference argument in one shared area used to apply
      *> GR5 to Format 2 too, so a keyword-less NUM after BY VALUE (leg 1) or BY CONTENT (legs 2 and 4) was not claimed,
      *> and A held a private copy: B displayed the old 1234. Leg 3: the later argument's B-AND steers the keyword-less
      *> NUM into the boolean node of the parse, and GR8 ("An argument that consists merely of a single identifier or
      *> literal is regarded as an identifier") still makes it identifier-2; the claim read only the arithmetic node and
      *> missed it. Leg 4 is Format 2 by the bare program-prototype-name (14.9.4.2, the AS phrase omitted), declared in
      *> the REPOSITORY paragraph; the program prototype definition in the group gives its formals (12.3.8.4 GR10 b)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227PRO IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 C PIC 9(4) BINARY.
       01 A PIC 9(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING C A B.
       END PROGRAM PB3227PRO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB3227PRO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) BINARY VALUE 7.
       01 NUM PIC 9(4) VALUE 1234.
       01 B1 PIC 1 VALUE B"1".
       01 B2 PIC 1 VALUE B"0".
       PROCEDURE DIVISION.
           CALL "PB3227VAL" AS NESTED USING BY VALUE N NUM NUM
           DISPLAY "AFTER 1: " NUM
           MOVE 1234 TO NUM
           CALL "PB3227REF" AS NESTED USING BY CONTENT N NUM NUM
           DISPLAY "AFTER 2: " NUM
           MOVE 1234 TO NUM
           CALL "PB3227BOO" AS NESTED USING NUM NUM BY CONTENT B1 B-AND B2
           DISPLAY "AFTER 3: " NUM
           MOVE 1234 TO NUM
           CALL PB3227PRO USING BY CONTENT N NUM NUM
           DISPLAY "AFTER 4: " NUM
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227VAL.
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
       END PROGRAM PB3227VAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227REF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 C PIC 9(4) BINARY.
       01 A PIC 9(4).
       01 AX REDEFINES A PIC X(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING C A B.
           MOVE "5678" TO AX
           DISPLAY "B 2: " B
           GOBACK.
       END PROGRAM PB3227REF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227BOO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 AX REDEFINES A PIC X(4).
       01 B PIC 9(4).
       01 C PIC 1.
       PROCEDURE DIVISION USING A B C.
           MOVE "5678" TO AX
           DISPLAY "B 3: " B
           GOBACK.
       END PROGRAM PB3227BOO.
       END PROGRAM PB3227MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3227PRO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 C PIC 9(4) BINARY.
       01 A PIC 9(4).
       01 AX REDEFINES A PIC X(4).
       01 B PIC 9(4).
       PROCEDURE DIVISION USING C A B.
           MOVE "5678" TO AX
           DISPLAY "B 4: " B
           GOBACK.
       END PROGRAM PB3227PRO.
*>--- test
*> id: pb237-call-prototype-argument-count
*> rules: [GR-14.9.4.4-7]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.4.4 general rule 7: "If the NESTED phrase is not specified,
      *> program-prototype-name-1 is used to determine the characteristics of the
      *> called program." 12.3.8.4 GR10 a) takes those characteristics from the
      *> same-externalized-name program definition in this compilation group, and
      *> 14.9.4.3 SR25 makes 14.8.2's conformance rules apply. 14.8.2.1: "The number of
      *> arguments in the activating element shall be equal to the number of formal
      *> parameters in the activated element" (trailing OPTIONAL formals excepted) -
      *> two arguments are supplied where the callee declares one.
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237NCE IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC 9(4).
       PROCEDURE DIVISION USING LK-A.
       END PROGRAM PB237NCE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237NARG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM ARG-PROTO AS "PB237NCE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) VALUE 1.
       01 WS-B PIC 9(4) VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           CALL ARG-PROTO USING WS-A WS-B.
           STOP RUN.
       END PROGRAM PB237NARG.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB237NCE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A PIC 9(4).
       PROCEDURE DIVISION USING LK-A.
       CMAIN.
           GOBACK.
       END PROGRAM PB237NCE.
*>--- test
*> id: pb3760_grouped_literal_before_boolean_argument_refused
*> rules: [GR-14.9.4.4-8]
*> portable: unverified
*>---
*> kb/Work PB3760 review R1-1, the sibling of pb3760_parenthesized_literal_group_formal_refused with a LATER boolean
*> argument. (3) is an arithmetic expression, not "merely ... a single identifier or literal":
*>   cite.py --check 14.9.4.4 "An argument that consists merely of a single identifier or literal is regarded as an identifier or literal rather than an arithmetic or boolean expression"
*>   -> OK  14.9.4.4 8)  (General rules)
*> and opposite the group formal LX 14.8.2.2 rule 2's MOVE question refuses it (COBOL1688), whatever follows it.
*> The B-AND of the second argument sends the parser's boolean look-ahead over the whole statement, so (3) is parsed
*> in a boolean-expression node, whose grouping parentheses the argument reduction used to unwrap to the literal 3:
*> the group formal then stored "3     ".
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760H.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B1V PIC 1(4) USAGE BIT VALUE B"1010".
01 B2V PIC 1(4) USAGE BIT VALUE B"0110".
PROCEDURE DIVISION.
MAIN.
    CALL "PB3760HX" AS NESTED USING BY CONTENT (3) BY CONTENT B1V B-AND B2V
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760HX.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(6).
01 LB PIC 1(4) USAGE BIT.
PROCEDURE DIVISION USING LX LB.
    GOBACK.
END PROGRAM PB3760HX.
END PROGRAM PB3760H.
*>--- test
*> id: pb3760_grouped_nonnumeric_literal_argument_refused
*> rules: [GR-14.9.4.4-8]
*> portable: unverified
*>---
*> kb/Work PB3760 review R1-1. ("AB") is neither literal-2 (it does not consist "merely of a single identifier or
*> literal", 14.9.4.4 8)) nor arithmetic-expression-1 (8.8.1.1 builds one from numeric operands), and as a
*> boolean-expression-1 it is the form
*>   cite.py --check 8.8.2 "a boolean expression enclosed in parentheses" -> OK  8.8.2
*> whose operand "AB" is no boolean operand, so the CALL is refused (COBOL1511). Without the later B-AND the argument
*> is not a boolean node at all and is a syntax error; with it, the argument reduction used to unwrap the
*> parentheses to the literal "AB" and pass it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760K.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B1V PIC 1(4) USAGE BIT VALUE B"1010".
01 B2V PIC 1(4) USAGE BIT VALUE B"0110".
PROCEDURE DIVISION.
MAIN.
    CALL "PB3760KX" AS NESTED USING ("AB") B1V B-AND B2V
    STOP RUN.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760KX.
DATA DIVISION.
LINKAGE SECTION.
01 LX PIC X(2).
01 LB PIC 1(4) USAGE BIT.
PROCEDURE DIVISION USING LX LB.
    GOBACK.
END PROGRAM PB3760KX.
END PROGRAM PB3760K.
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
