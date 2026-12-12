*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1367-define-off-override
*> rules: [FMT-7.3.11.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.11.2 general format (cite.py --check 7.3.11.2 "OVERRIDE" -> OK): >>DEFINE compilation-variable-name-1
*> AS { { arithmetic-expression-1 | boolean-expression-1 | literal-1 | PARAMETER } [ OVERRIDE ] | OFF }. kb/Work PB1367. Fixed form.
*> OVERRIDE qualifies the value alternative only: OFF is an alternative of the OUTER brace.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1367N02.
       PROCEDURE DIVISION.
       >>DEFINE X AS OFF OVERRIDE
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb1367-define-off-override-in-omitted-branch
*> rules: [FMT-7.3.11.2]
*> portable: unverified
*>---
*> 7.2.1 requires compiler directives to be syntactically correct in the initial source text, and the false path of an
*> IF directive is part of that text (7.2.1 Step 1: the lines of a false path "may be omitted from the expanded compilation
*> group", which permits not INCORPORATING them, never accepting a malformed directive among them). kb/Work PB1363. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1367N06.
       PROCEDURE DIVISION.
       >>IF 1 = 2
       >>DEFINE X AS OFF OVERRIDE
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1367-define-operand-malformed-in-omitted-branch
*> rules: [FMT-7.3.11.2]
*> portable: unverified
*>---
*> 7.2.1 requires compiler directives to be syntactically correct in the initial source text, and the false path of an
*> IF directive is part of that text (7.2.1 Step 1: the lines of a false path "may be omitted from the expanded compilation
*> group", which permits not INCORPORATING them, never accepting a malformed directive among them). kb/Work PB1363. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1367N05.
       PROCEDURE DIVISION.
       >>IF 1 = 2
       >>DEFINE X AS 1 +
       >>END-IF
           STOP RUN.
*>--- test
*> id: pb1367-define-without-name
*> rules: [FMT-7.3.11.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.11.2 general format (cite.py --check 7.3.11.2 "OVERRIDE" -> OK): >>DEFINE compilation-variable-name-1
*> AS { { arithmetic-expression-1 | boolean-expression-1 | literal-1 | PARAMETER } [ OVERRIDE ] | OFF }. kb/Work PB1367. Fixed form.
*> compilation-variable-name-1 is required.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1367N01.
       PROCEDURE DIVISION.
       >>DEFINE
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb1367-define-without-operand
*> rules: [FMT-7.3.11.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.11.2 general format (cite.py --check 7.3.11.2 "OVERRIDE" -> OK): >>DEFINE compilation-variable-name-1
*> AS { { arithmetic-expression-1 | boolean-expression-1 | literal-1 | PARAMETER } [ OVERRIDE ] | OFF }. kb/Work PB1367. Fixed form.
*> One alternative of the outer brace shall be selected: a name with no operand matches no format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1367N03.
       PROCEDURE DIVISION.
       >>DEFINE X AS
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb1367-define-words-after-off
*> rules: [FMT-7.3.11.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.11.2 general format (cite.py --check 7.3.11.2 "OVERRIDE" -> OK): >>DEFINE compilation-variable-name-1
*> AS { { arithmetic-expression-1 | boolean-expression-1 | literal-1 | PARAMETER } [ OVERRIDE ] | OFF }. kb/Work PB1367. Fixed form.
*> OFF is the whole operand; a word after it is neither OVERRIDE nor an inline comment (7.3.3 SR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1367N04.
       PROCEDURE DIVISION.
       >>DEFINE X AS OFF JUNK
           DISPLAY "A".
           STOP RUN.
*>--- test
*> id: pb1367_define_general_format_alternatives
*> rules: [FMT-7.3.11.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 7.3.11.2 general format (kb/Work PB1367):
      *>   >>DEFINE compilation-variable-name-1 [AS] { { literal | arithmetic-expression | boolean-expression |
      *>   PARAMETER } [OVERRIDE] | OFF }
      *> (cite.py --check 7.3.11.2 "OVERRIDE" -> OK). Every alternative the 2002 format prints is written here (the
      *> boolean-expression alternative is a 2023 addition, so it is pb5601_define_boolean_expression's, kb/Work PB5601):
      *> AS present and omitted; a numeric literal, an alphanumeric literal, a boolean literal (B"1111"), an arithmetic
      *> expression (7.3.6: 2 * 3 + 1 = 7); OVERRIDE after a value; OFF with and without AS; PARAMETER with and
      *> without OVERRIDE, whose names have no value in the operating environment so 7.3.11.4 GR4 leaves them undefined.
      *> Each IF below selects the line that names the alternative it checks.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1367OK.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>DEFINE A1 AS 1
       >>DEFINE A2 2
       >>DEFINE A3 AS "TXT"
       >>DEFINE A4 AS 2 * 3 + 1
       >>DEFINE A5 AS B"1111"
       >>DEFINE A6 AS 5
       >>DEFINE A6 AS 6 OVERRIDE
       >>DEFINE A7 7 OVERRIDE
       >>DEFINE A8 AS 1
       >>DEFINE A8 AS OFF
       >>DEFINE A9 9
       >>DEFINE A9 OFF
       >>DEFINE PB1367UNSET1 AS PARAMETER
       >>DEFINE PB1367UNSET2 PARAMETER OVERRIDE
       >>IF A1 = 1
           DISPLAY "A1".
       >>END-IF
       >>IF A2 = 2
           DISPLAY "A2".
       >>END-IF
       >>IF A3 = "TXT"
           DISPLAY "A3".
       >>END-IF
       >>IF A4 = 7
           DISPLAY "A4".
       >>END-IF
       >>IF A5 = B"1111"
           DISPLAY "A5".
       >>END-IF
       >>IF A6 = 6
           DISPLAY "A6".
       >>END-IF
       >>IF A7 = 7
           DISPLAY "A7".
       >>END-IF
       >>IF A8 IS NOT DEFINED
           DISPLAY "A8".
       >>END-IF
       >>IF A9 IS NOT DEFINED
           DISPLAY "A9".
       >>END-IF
       >>IF PB1367UNSET1 IS NOT DEFINED
           DISPLAY "P1".
       >>END-IF
       >>IF PB1367UNSET2 IS NOT DEFINED
           DISPLAY "P2".
       >>END-IF
           GOBACK.
END PROGRAM PB1367OK.
*>--- test
*> id: pb3119-define-refused-then-referenced
*> rules: [FMT-7.3.11.2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.11.2 general format (cite.py --check 7.3.11.2 "OVERRIDE" -> OK): the operand of a >>DEFINE is an
*> arithmetic-expression, a boolean-expression or a literal; `1 +` is none of them, so the directive is refused (kb/Work PB3119).
*> The refusal is reported ONCE, at the >>DEFINE. The >>IF lines that then name FOO, in a comparison, in an arithmetic
*> operand and in a boolean expression, add nothing: FOO is the name of a refused definition, not a name nobody wrote.
*> (That the later lines report nothing is held by ConditionalCompilationDefineTests; a harness expectation names only
*> the diagnostic that must appear.)
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3119N01.
>>DEFINE FOO AS 1 +
>>IF FOO = 2
>>END-IF
>>IF FOO + 1 = 2
>>END-IF
>>IF B"1" AND FOO
>>END-IF
PROCEDURE DIVISION.
MAIN.
    STOP RUN.
*>--- test
*> id: pb1368-cobol-words-numeric-variable
*> rules: [GR-7.3.11.4-1]
*> portable: unverified
*>---
      *> 7.3.11.4 GR1 lets a compilation-variable-name stand in a directive "where a literal of the category
      *> associated with the name is permitted"; every COBOL-WORDS literal is alphanumeric (7.3.10.3 SR2), so a
      *> NUMERIC variable there is refused (kb/Work PB1368).
       >>DEFINE NUM AS 3
       >>COBOL-WORDS UNDEFINE NUM
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368CWNUM.
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1368_compilation_variable_timeline
*> rules: [GR-7.3.11.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1368 - the compilation-variable table read OUTSIDE conditional compilation (ISO 7.3.11.4 GR1,
      *> 2023): "compilation-variable-name-1 may be used in the compilation group in any compiler directive where a
      *> literal of the category associated with the name is permitted, ... or in a constant entry where the FROM
      *> phrase is specified."
      *> (1) A COBOL-WORDS literal slot (7.3.10.3 SR2: each literal is alphanumeric): W1 and W2 reference
      *>     "DISPLAY" and "SHOW", so EQUATE W1 WITH W2 makes SHOW a synonym of DISPLAY (7.3.10.4 GR2).
      *> (2) PUSH / POP restore the table (7.3.22.4 GR3 "all instances", 7.3.20.4 GR1): V is 1, PUSH DEFINE saves
      *>     the table, V becomes 2 for CV2, POP DEFINE restores V = 1 for CV1.
      *> The negative half: negative/pb1368-cobol-words-numeric-variable (a numeric variable in an alphanumeric
      *> literal slot).
       >>DEFINE W1 AS "DISPLAY"
       >>DEFINE W2 AS "SHOW"
       >>COBOL-WORDS EQUATE W1 WITH W2
       >>DEFINE V AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368TIMELINE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>PUSH DEFINE
       >>DEFINE V AS 2 OVERRIDE
       01 CV2 CONSTANT FROM V.
       >>POP DEFINE
       01 CV1 CONSTANT FROM V.
       PROCEDURE DIVISION.
           SHOW "CV1=" CV1 " CV2=" CV2
           GOBACK.
END PROGRAM PB1368TIMELINE.
*>--- test
*> id: pb1368-constant-from-defined-later
*> rules: [GR-7.3.11.4-1, SR-13.10.3-8]
*> portable: unverified
*>---
      *> 7.3.11.4 GR1 scopes a definition to the "text that follows a DEFINE directive", so a DEFINE written after
      *> the constant entry does not reach it; 13.10.3 SR8 then refuses FROM LATER (kb/Work PB1368).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368LATER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT FROM LATER.
       >>DEFINE LATER AS 5
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1368_constant_from_compilation_variable
*> rules: [GR-7.3.11.4-1, SR-8.3.2.2-1, GR-13.10.4-1, GR-13.10.4-2, FMT-13.10.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1368 / PB1228 - CONSTANT ... FROM compilation-variable-name-1 (ISO 13.10, 2002).
      *> 7.3.11.4 GR1: "In text that follows a DEFINE directive specifying compilation-variable-name-1 without the
      *> OFF phrase, compilation-variable-name-1 may be used ... in a constant entry where the FROM phrase is
      *> specified." 13.10.4 GR1: the constant is "as if ... the text represented by compilation-variable-name-1
      *> were written where constant-name-1 is written"; GR2: its class and category are those of that literal.
      *>   CN = 3     a numeric literal (an integer, so it may set a PICTURE repetition, 13.10.3 SR2)
      *>   CA = ABC   an alphanumeric literal
      *>   CE = 14    an arithmetic expression, 2 + 3 * 4 (7.3.11.4 GR6 evaluates it when the DEFINE is processed)
      *>   CR = 2.5   a non-integer numeric literal: R2 = CR * 2 = 5.0
      *>   J  = 42    FROM CQ names the COMPILATION VARIABLE CQ, never the constant CQ (= 7) beside it:
      *>              8.3.2.2 1) "a compilation-variable-name may be the same as any other type of user-defined word"
      *>   CT = 1     the definition in force AT THE ENTRY: T is redefined to 2 (OVERRIDE) only after CT
      *>   CU = 2     ... and CU, written after the redefinition, reads 2
      *>   W  = ZZZ   PIC X(CN)
      *> The negative halves: negative/constant-from-compilation-variable (never defined, 13.10.3 SR8),
      *> negative/pb1368-constant-from-after-define-off (7.3.11.4 GR2) and
      *> negative/pb1368-constant-from-defined-later (a DEFINE after the entry does not reach it).
       >>DEFINE N AS 3
       >>DEFINE A AS "ABC"
       >>DEFINE E AS 2 + 3 * 4
       >>DEFINE R AS 2.5
       >>DEFINE CQ AS 42
       >>DEFINE T AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1368CFROM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CN CONSTANT FROM N.
       01 CA CONSTANT FROM A.
       01 CE CONSTANT FROM E.
       01 CR CONSTANT FROM R.
       01 CQ CONSTANT AS 7.
       01 J  CONSTANT FROM CQ.
       01 CT CONSTANT FROM T.
       >>DEFINE T AS 2 OVERRIDE
       01 CU CONSTANT FROM T.
       01 W  PIC X(CN).
       01 R2 PIC 9V9.
       PROCEDURE DIVISION.
           MOVE ALL "Z" TO W
           COMPUTE R2 = CR * 2
           DISPLAY "CN=" CN " CA=" CA " CE=" CE " J=" J " CQ=" CQ
           DISPLAY "CT=" CT " CU=" CU " W=" W " R2=" R2
           GOBACK.
END PROGRAM PB1368CFROM.
