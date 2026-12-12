      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c06_define_override_rebinds
      *> rules: [GR-7.3.11.4-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.11.4 GR3 DEFINE directive — OVERRIDE unconditionally
      *>   rebinds the compilation variable
      *> Rule: "If the OVERRIDE phrase is specified,
      *>   compilation-variable-name-1 is
      *> unconditionally set to reference the value of the specified
      *>   operand."
      *>   cite.py --check 7.3.11.4 "If the OVERRIDE phrase is
      *>     specified,
      *>   compilation-variable-name-1 is unconditionally set to
      *>     reference the value of the
      *>   specified operand."  -> OK  §2023:7.3.11.4 GR3  (General rules)
      *> Context: without OVERRIDE (and without OFF) a redefinition must
      *>   repeat the value
      *> of the last previous DEFINE of the name:
      *>   cite.py --check 7.3.11.3 "the last previous DEFINE directive
      *>     referring to
      *>   compilation-variable-name-1 shall have specified the same
      *>     value"
      *>   -> OK  §2023:7.3.11.3 SR2  (Syntax rules)
      *> and the name may then be used wherever a literal of its
      *>   category is permitted:
      *>   cite.py --check 7.3.11.4 "compilation-variable-name-1 may be
      *>     used in the
      *>   compilation group in any compiler directive where a literal
      *>     of the category
      *>   associated with the name is permitted"  -> OK  §2023:7.3.11.4 GR1
      *>     (General rules)
      *> Derivation of each expected line:
      *>   A V=2  V is 1, then "AS 2 OVERRIDE": GR3 sets V to 2
      *>     regardless of SR2, so
      *>          >>IF V = 2 keeps the first branch (V = 1 would print A
      *>            V=1).
      *>   B V=1  "AS 1 OVERRIDE" sets V back to 1; >>IF V = 1 keeps its
      *>     branch.
      *>   C V=1  a plain "DEFINE V AS 1" (no OVERRIDE) is legal only
      *>     because the LAST
      *>          previous DEFINE of V (the override) specified the
      *>            value 1 (SR2 third
      *>          arm); the program compiles and V is still 1.
      *>   D W=5  W is the alphanumeric "X"; "AS 5 OVERRIDE" rebinds it
      *>     unconditionally,
      *>          even to a numeric literal, so >>IF W = 5 (a numeric
      *>            relation, legal
      *>          only because W is now numeric) keeps its branch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06A.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>DEFINE V AS 2 OVERRIDE
       >>IF V = 2
           DISPLAY "A V=2".
       >>ELSE
           DISPLAY "A V=1".
       >>END-IF
       >>DEFINE V AS 1 OVERRIDE
       >>IF V = 1
           DISPLAY "B V=1".
       >>ELSE
           DISPLAY "B V=2".
       >>END-IF
       >>DEFINE V AS 1
       >>IF V = 1
           DISPLAY "C V=1".
       >>ELSE
           DISPLAY "C V=OTHER".
       >>END-IF
       >>DEFINE W AS "X"
       >>DEFINE W AS 5 OVERRIDE
       >>IF W = 5
           DISPLAY "D W=5".
       >>ELSE
           DISPLAY "D W=OTHER".
       >>END-IF
           GOBACK.
       END PROGRAM L1C06A.
      *>--- test
      *> id: l1c06_define_literal_categories
      *> rules: [GR-7.3.11.4-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.11.4 GR8 DEFINE directive — literal-1 of every
      *>   category is what the name references
      *> Rule: "If literal-1 is specified, compilation-variable-name-1
      *>   references literal-1."
      *>   cite.py --check 7.3.11.4 "If literal-1 is specified,
      *>     compilation-variable-name-1
      *>   references literal-1."  -> OK  §2023:7.3.11.4 GR8  (General rules)
      *>   cite.py --check 7.3.11.4 "If the operand of the DEFINE
      *>     directive consists of a
      *>   single numeric literal, that operand is treated as a literal,
      *>     not as an
      *>   arithmetic-expression."  -> OK  §2023:7.3.11.4 GR5  (General rules)
      *>   cite.py --check 7.3.11.4 "compilation-variable-name-1 may be
      *>     used in the
      *>   compilation group in any compiler directive where a literal
      *>     of the category
      *>   associated with the name is permitted"  -> OK  §2023:7.3.11.4 GR1
      *>     (General rules)
      *> The observable is a constant conditional expression, whose
      *>   operands must be of the
      *> same category and, when not numeric, compared only for
      *>   (in)equality:
      *>   cite.py --check 7.3.8.2 "The operands shall be of the same
      *>     category."
      *>   -> OK  §2023:7.3.8.2 SR1a.1  (Syntax rules)
      *>   cite.py --check 7.3.8.2 "If literals are specified and they
      *>     are not numeric
      *>   literals, the relational operator shall be"  -> OK  §2023:7.3.8.2
      *>     1) a) 2.
      *> Derivation of each expected line (each name must equal ITS
      *>   literal and differ
      *> from a near-miss literal of the same category; a wrong binding
      *>   prints -WRONG):
      *>   NUM=3      NUM references the numeric literal 3 (GR5 + GR8):
      *>     3 = 3, NOT > 3.
      *>   FRC=1.5    FRC references 1.5 (not truncated): = 1.5 and NOT
      *>     = 1.
      *>   ALN=ABC    ALN references "ABC": = "ABC", NOT = "ABD".
      *>   NAT=AB     NAT references the national literal N"AB": =
      *>     N"AB", NOT = N"AC".
      *>   BOO=10     BOO references the boolean literal B"10": = B"10",
      *>     NOT = B"01".
      *>   HEX=A      HEX references X"41", the alphanumeric literal
      *>     whose one character
      *>              is code 41 (DOC-A.1-95: U+0041, 'A'): = "A", NOT =
      *>                "B".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06B.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE NUM AS 3
       >>DEFINE FRC AS 1.5
       >>DEFINE ALN AS "ABC"
       >>DEFINE NAT AS N"AB"
       >>DEFINE BOO AS B"10"
       >>DEFINE HEX AS X"41"
       >>IF NUM = 3 AND NOT NUM > 3
           DISPLAY "NUM=3".
       >>ELSE
           DISPLAY "NUM-WRONG".
       >>END-IF
       >>IF FRC = 1.5 AND NOT FRC = 1
           DISPLAY "FRC=1.5".
       >>ELSE
           DISPLAY "FRC-WRONG".
       >>END-IF
       >>IF ALN = "ABC" AND ALN NOT = "ABD"
           DISPLAY "ALN=ABC".
       >>ELSE
           DISPLAY "ALN-WRONG".
       >>END-IF
       >>IF NAT = N"AB" AND NAT NOT = N"AC"
           DISPLAY "NAT=AB".
       >>ELSE
           DISPLAY "NAT-WRONG".
       >>END-IF
       >>IF BOO = B"10" AND BOO NOT = B"01"
           DISPLAY "BOO=10".
       >>ELSE
           DISPLAY "BOO-WRONG".
       >>END-IF
       >>IF HEX = "A" AND HEX NOT = "B"
           DISPLAY "HEX=A".
       >>ELSE
           DISPLAY "HEX-WRONG".
       >>END-IF
           GOBACK.
       END PROGRAM L1C06B.
      *>--- test
      *> id: pb5599_define_name_flag_85
      *> rules: [SR-7.3.11.3-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5599 - FLAG-85 is a compiler-directive word of
      *> §2002:8.12 and §2014:8.12 and of no later list: §2023:8.12 drops
      *> it (with FLAG-NATIVE-ARITHMETIC). So the DEFINE below is refused
      *> at 2002 and 2014 (COBOL2650,
      *> wiseowl/diagnostics/pb5599_define_name_flag_85.json) and
      *> defines an ordinary compilation variable at 2023.
      *>   cite.py: OK  §2002:7.2.9.2 SR1  "Compilation-variable-name-1
      *>   shall not be the same as a compiler-directive reserved word"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5599F8.
       PROCEDURE DIVISION.
       >>DEFINE FLAG-85 AS 1
       >>IF FLAG-85 = 1
           DISPLAY "FLAG-85".
       >>END-IF
           GOBACK.
       END PROGRAM PB5599F8.
      *>--- test
      *> id: pb5599_define_name_push
      *> rules: [SR-7.3.11.3-1]
      *> accept: [2002, 2014]
      *> portable: unverified
      *>---
      *> kb/Work PB5599 - the compiler-directive words are an edition's
      *> own list. §2002:8.12 and §2014:8.12 do not print PUSH or EQUATE
      *> (§2023:8.12 adds them with the PUSH and EQUATE directives), so at
      *> 2002 and 2014 each is an ordinary compilation-variable-name;
      *> at 2023 each is a compiler-directive word and the DEFINE is
      *> refused (COBOL2650,
      *> wiseowl/diagnostics/pb5599_define_name_push.json).
      *>   cite.py: OK  §2002:7.2.9.2 SR1  "Compilation-variable-name-1
      *>   shall not be the same as a compiler-directive reserved word"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5599PU.
       PROCEDURE DIVISION.
       >>DEFINE PUSH AS 1
       >>DEFINE EQUATE AS 2
       >>IF PUSH = 1
           DISPLAY "PUSH".
       >>END-IF
       >>IF EQUATE = 2
           DISPLAY "EQUATE".
       >>END-IF
           GOBACK.
       END PROGRAM PB5599PU.
      *>--- test
      *> id: pb5703_define_name_2014_exception_name
      *> rules: [SR-7.3.11.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5703 - §2002:8.12 reserves in compiler directives the
      *> exception-names of §2002:14.5.12.1 only. EC-FLOW-SEARCH is on
      *> the 2014 and 2023 lists, so at 2002 it is an ordinary
      *> compilation-variable-name and from 2014 the DEFINE is refused
      *> (COBOL2650,
      *> wiseowl/diagnostics/pb5703_define_name_2014_exception_name.json).
      *>   cite.py: OK  §2002:7.2.9.2 SR1  "Compilation-variable-name-1
      *>   shall not be the same as a compiler-directive reserved word"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5703DF.
       PROCEDURE DIVISION.
       >>DEFINE EC-FLOW-SEARCH AS 1
       >>IF EC-FLOW-SEARCH = 1
           DISPLAY "A".
       >>END-IF
           GOBACK.
       END PROGRAM PB5703DF.
      *>--- test
      *> id: l1c06-define-boolean-numeric-operand
      *> rules: [SR-7.3.11.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.11.3 SR4 DEFINE directive — boolean-expression-1 with
      *>   a non-boolean operand
      *> Rule: "Boolean-expression-1 shall be formed in accordance with
      *>   7.3.7, Compile-time
      *> boolean expressions."
      *>   cite.py --check 7.3.11.3 "Boolean-expression-1 shall be
      *>     formed in accordance
      *>   with 7.3.7"  -> OK  §2023:7.3.11.3 SR4  (Syntax rules)
      *>   cite.py --check 7.3.7.2 "all operands shall be boolean
      *>     literals or boolean
      *>   expressions in which all operands are boolean literals"
      *>   -> OK  §2023:7.3.7.2 SR1  (Syntax rule)
      *> B"1" B-AND 1 is a boolean expression whose second operand is
      *>   the NUMERIC literal
      *> 1, not a boolean literal, so the DEFINE violates SR4 via
      *>   §2023:7.3.7.2 SR1 and shall be
      *> rejected (COBOL1619, directive-expression-violation).
      *>   Everything else is legal:
      *> removing "B-AND 1" leaves a valid DEFINE of a boolean literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C06C.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE BX AS B"1" B-AND 1
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: pb5601_define_boolean_expression
      *> rules: [SR-7.3.11.3-4, GR-7.3.11.4-7]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5601 - a boolean EXPRESSION as the DEFINE operand.
      *> §2023:7.3.11.2 prints boolean-expression-1 beside arithmetic-
      *> expression-1 and literal-1 in the DEFINE format; §2002:7.2.9.1
      *> and §2014:7.3.9.1 print only arithmetic-expression-1, literal-1,
      *> PARAMETER and OFF, so below 2023 the directive is refused
      *> (COBOL0900, wiseowl/diagnostics/pb5601_define_boolean_expression.json).
      *>   cite.py: OK  §2023:7.3.11.4 GR7  "If boolean-expression-1 is
      *>   specified, boolean-expression-1 is evaluated according to 7.3.7"
      *> B-OR sets a bit when either operand has it: B"1100" B-OR B"0011"
      *> is B"1111". B-NOT inverts each bit: B-NOT B"0101" is B"1010".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5601OK.
       PROCEDURE DIVISION.
       >>DEFINE V AS B"1100" B-OR B"0011"
       >>DEFINE W AS B-NOT B"0101"
       >>IF V = B"1111"
           DISPLAY "V".
       >>END-IF
       >>IF W = B"1010"
           DISPLAY "W".
       >>END-IF
           GOBACK.
       END PROGRAM PB5601OK.
