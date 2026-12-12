*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4893-interface-externalized-method-name
*> rules: [GR-14.9.23.4-2]
*> accept: [2002]
*>---
*> kb/Work PB4893: literal-1 names the method to invoke "as described in 8.3.2.2, User-defined words" (GR 2a), that is by
*> the name the method is externalized under, which is literal-1 of its METHOD-ID when one is written (11.7.4 GR 1b). The
*> interface prototype and its implementation are both METHOD-ID. PB4893GETX AS "PB4893GETY", so "PB4893GETY" selects the
*> method through a class-typed receiver, an interface-typed receiver and an inline invocation through the interface alike,
*> and each activation returns "0042", which the three DISPLAYs print.
IDENTIFICATION DIVISION.
INTERFACE-ID. PB4893I.
PROCEDURE DIVISION.
METHOD-ID. PB4893GETX AS "PB4893GETY".
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(4).
PROCEDURE DIVISION RETURNING R.
END METHOD PB4893GETX.
END INTERFACE PB4893I.

IDENTIFICATION DIVISION.
CLASS-ID. PB4893C INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE
    INTERFACE PB4893I.
OBJECT. IMPLEMENTS PB4893I.
PROCEDURE DIVISION.
METHOD-ID. PB4893GETX AS "PB4893GETY".
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(4).
PROCEDURE DIVISION RETURNING R.
    MOVE "0042" TO R.
    GOBACK.
END METHOD PB4893GETX.
END OBJECT.
END CLASS PB4893C.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB4893P.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB4893C
    INTERFACE PB4893I.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC X(4) VALUE "0007".
01 C USAGE OBJECT REFERENCE PB4893C.
01 I USAGE OBJECT REFERENCE PB4893I.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE PB4893C "NEW" RETURNING C.
    SET I TO C.
    INVOKE C "PB4893GETY" RETURNING N.
    DISPLAY N.
    MOVE "0007" TO N.
    INVOKE I "PB4893GETY" RETURNING N.
    DISPLAY N.
    MOVE "0007" TO N.
    MOVE I :: "PB4893GETY" TO N.
    DISPLAY N.
    GOBACK.
END PROGRAM PB4893P.
*>--- test
*> id: pb4893-interface-externalized-method-name-at-85
*> rules: [GR-14.9.23.4-2]
*>---
*> kb/Work PB4893: the INVOKE of a method through an interface-typed receiver by its externalized name is a COBOL-2002
*> facility (INTERFACE-ID, CLASS-ID, METHOD-ID ... AS and the INVOKE statement are each 2002 introductions), so at
*> --std 85 the version-conformance pass refuses the program (COBOL0900) rather than binding the invocation.
IDENTIFICATION DIVISION.
INTERFACE-ID. PB4893J.
PROCEDURE DIVISION.
METHOD-ID. PB4893JGETX AS "PB4893JGETY".
DATA DIVISION.
LINKAGE SECTION.
01 R PIC X(4).
PROCEDURE DIVISION RETURNING R.
END METHOD PB4893JGETX.
END INTERFACE PB4893J.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB4893Q.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    INTERFACE PB4893J.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC X(4) VALUE "0007".
01 I USAGE OBJECT REFERENCE PB4893J.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE I "PB4893JGETY" RETURNING N.
    DISPLAY N.
    STOP RUN.
END PROGRAM PB4893Q.
*>--- test
*> id: pb3760_invoke_grouped_literal_before_boolean_argument_refused
*> rules: [GR-14.9.23.4-4]
*> portable: unverified
*>---
*> kb/Work PB3760 review R1-1, the INVOKE lane of pb3760_grouped_literal_before_boolean_argument_refused. INVOKE's
*> own GR4 is CALL's GR8 sentence:
*>   cite.py --check 14.9.23.4 "An argument that consists merely of a single identifier or literal is regarded as an identifier or literal rather than an arithmetic or boolean expression"
*>   -> OK  14.9.23.4 4)  (General rules)
*> so (3) is an arithmetic expression, and opposite the group formal LX 14.8.2.2 rule 2's MOVE question refuses it
*> (COBOL0828), whatever follows it. The later argument's B-AND puts (3) in a boolean-expression node, whose grouping
*> parentheses the argument reduction used to unwrap to the literal 3, which the group formal then stored.
IDENTIFICATION DIVISION.
CLASS-ID. PB3760JK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE CLASS PB3760JK.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MG.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(6).
01 LB PIC 1(4) USAGE BIT.
PROCEDURE DIVISION USING LX LB.
    GOBACK.
END METHOD MG.
END OBJECT.
END CLASS PB3760JK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760J.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB3760JK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE PB3760JK.
01 B1V PIC 1(4) USAGE BIT VALUE B"1010".
01 B2V PIC 1(4) USAGE BIT VALUE B"0110".
PROCEDURE DIVISION.
MAIN.
    INVOKE PB3760JK "NEW" RETURNING O
    INVOKE O "MG" USING BY CONTENT (3) BY CONTENT B1V B-AND B2V
    STOP RUN.
END PROGRAM PB3760J.
*>--- test
*> id: pb3760_invoke_parenthesized_literal_group_formal_refused
*> rules: [GR-14.9.23.4-4]
*> portable: unverified
*>---
*> kb/Work PB3760, the INVOKE lane of pb3760_parenthesized_literal_group_formal_refused. INVOKE's own GR4 is
*> CALL's GR8 sentence:
*>   cite.py --check 14.9.23.4 "An argument that consists merely of a single identifier or literal is regarded as an identifier or literal"
*>   -> OK  14.9.23.4 4)  (General rules)
*> so (3) is an arithmetic expression, and opposite the group formal LX 14.8.2.2 rule 2's MOVE question refuses it
*> (COBOL0828). The bind-time conformance used to recover the literal 3 from the bound expression and accept it,
*> and the code generator, which had only the expression, then failed with an internal error.
IDENTIFICATION DIVISION.
CLASS-ID. PB3760BK INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE CLASS PB3760BK.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. MG.
DATA DIVISION.
LINKAGE SECTION.
01 LX.
   05 LXA PIC X(6).
PROCEDURE DIVISION USING LX.
    GOBACK.
END METHOD MG.
END OBJECT.
END CLASS PB3760BK.

IDENTIFICATION DIVISION.
PROGRAM-ID. PB3760B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS PB3760BK.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE PB3760BK.
PROCEDURE DIVISION.
MAIN.
    INVOKE PB3760BK "NEW" RETURNING O
    INVOKE O "MG" USING BY CONTENT (3)
    STOP RUN.
END PROGRAM PB3760B.
*>--- test
*> id: pb46_invoke_by_content_expression
*> rules: [GR-14.9.23.4-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO 14.9.23.2 — the INVOKE general format's BY CONTENT branch admits
      *> `arithmetic-expression-1 | boolean-expression-1 | identifier-5 |
      *> literal-2`. Read off the RENDERED figure, not the prose.
      *>
      *> `invokeArgument` admitted only `(dataReference | literal)`, and the
      *> failure was NOT a parse error (fix-queue PB46). `BY CONTENT N + 1`
      *> matched `N` as a dataReference and started a SECOND argument at `+ 1`,
      *> so the statement reported COBOL0828 "2 USING argument(s) for 1
      *> formal parameter(s)" — an arity diagnostic about a rule the program
      *> does not violate, pointing the reader at the method signature. A silent
      *> mis-parse is worse than a rejection.
      *>
      *> 14.8.2.3.3 2) a) governs the crossing: "the conformance rules are
      *> the same as for a COMPUTE statement", so the formal must be
      *> category numeric. The non-conforming pairing is the negative fixture
      *> pb46-invoke-by-content-expression-alphanumeric-formal.
      *>
      *> ⚠ THE CONTROLS BELOW ARE THE POINT AS MUCH AS THE FIX IS. A first cut
      *> wrote the alternation as `(nonNumericLiteral | arithmeticExpression)`,
      *> and because `arithmeticExpression` SUBSUMES `dataReference`, a bare
      *> `BY CONTENT A` silently began matching the expression arm — losing the
      *> 14.9.23.3 SR9/SR10 object-data rules, the 14.8.2.3.2 conformance check
      *> and the ref-mod handling — while `BY CONTENT "XY"` stopped binding at
      *> all. Both are asserted here so that regression cannot return.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB46BYCONTENT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPB46X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CPB46X.
       01 N PIC S9(4) VALUE 5.
       01 A PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CPB46X "NEW" RETURNING O.
      *> 1-2 — arithmetic-expression-1, the operand the format admits and the
      *> grammar refused. 5+1 = 6; 5*2-3 = 7.
           INVOKE O "TAKEN" USING BY CONTENT N + 1.
           INVOKE O "TAKEN" USING BY CONTENT N * 2 - 3.
      *> 3 — a sole identifier under BY CONTENT still takes the IDENTIFIER path.
           INVOKE O "TAKEN" USING BY CONTENT N.
      *> 4 — a numeric literal under BY CONTENT.
           INVOKE O "TAKEN" USING BY CONTENT 42.
      *> 5-6 — the alphanumeric controls: a literal and an identifier.
           INVOKE O "TAKEA" USING BY CONTENT "XY".
           INVOKE O "TAKEA" USING BY CONTENT A.
      *> 7-8 — the other passing modes are untouched.
           INVOKE O "TAKEN" USING BY REFERENCE N.
           INVOKE O "TAKEN" USING N.
           GOBACK.
       END PROGRAM PB46BYCONTENT.

       IDENTIFICATION DIVISION.
       CLASS-ID. CPB46X INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC S9(4).
       PROCEDURE DIVISION USING P.
       M.
           DISPLAY "N=[" P "]".
       END METHOD TAKEN.
       METHOD-ID. TAKEA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q PIC X(4).
       PROCEDURE DIVISION USING Q.
       M.
           DISPLAY "A=[" Q "]".
       END METHOD TAKEA.
       END OBJECT.
       END CLASS CPB46X.
*>--- test
*> id: ec_oo_null_invoke
*> rules: [GR-14.9.23.4-5]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> ISO §2023:14.9.23.4 GR5: "If identifier-1 is null, the EC-OO-NULL exception condition is set to exist and
      *> execution of the INVOKE statement is terminated." Table 13: Fatal, so the USE declarative runs and
      *> RESUME AT NEXT STATEMENT (§2023:14.9.33) keeps the run unit alive past the terminated INVOKE.
      *>
      *> O is an object reference that is never given an instance, so INVOKE O "PING" invokes on null. Before
      *> this fix the runtime threw uncaught: no statement guard was emitted around an INVOKE, so the
      *> declarative could not select and the run unit died with the condition unhandled.
      *>
      *> The condition is raised only because checking for it is enabled here (§2023:14.6.13.1.1); with checking
      *> off no condition is raised and the run unit ends (kb/Work PB6353, golden
      *> pb6353_unchecked_oo_null_raises_no_condition).
      >>TURN EC-OO-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOONULL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPING.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CPING.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-NULL.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE O "PING".
           DISPLAY "AFTER".
           STOP RUN.
       END PROGRAM ECOONULL.

       IDENTIFICATION DIVISION.
       CLASS-ID. CPING.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS CPING.
*>--- test
*> id: pb6353_unchecked_oo_null_raises_no_condition
*> rules: [GR-14.9.23.4-5]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB6353 - an INVOKE on a null object reference whose EC-OO-NULL checking is NOT
      *> enabled raises no exception condition, so the ACTIVATING element, which has checking
      *> enabled, never sees one.
      *>   cite.py: OK 14.9.23.4 GR5 "If identifier-1 is null, the EC-OO-NULL exception condition
      *>   is set to exist and execution of the INVOKE statement is terminated".
      *>   cite.py: OK 14.6.13.1.1 "If no exception is detected during the execution of a statement
      *>   or if checking for an exception that occurs is not enabled, no exception condition is
      *>   raised".
      *> MAIN enables EC-OO-NULL (its CALL statement is the activating element, with a USE
      *> declarative that would RESUME AT NEXT STATEMENT); SUB does not, and invokes a method on
      *> an object reference that was never given an object. The standard names no outcome for the
      *> unchecked INVOKE, and a typed INVOKE has no receiver to proceed with, so the
      *> implementor-defined one here is to END the run unit, as for the other unchecked
      *> violations (kb/Work PB6298).
      *> Expected: "BEFORE CALL" is displayed, then the run unit ends. Each leg fails alone: the
      *> declarative's "HANDLED" appears if the stop names the condition to MAIN's guard (the
      *> defect); "SUB CONTINUED" or "AFTER CALL" appears if anything resumes.
       >>TURN EC-OO-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6353MAIN.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-NULL.
       H-P.
           DISPLAY "HANDLED " FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "BEFORE CALL"
           CALL "P6353SUB"
           DISPLAY "AFTER CALL"
           STOP RUN.
       END PROGRAM P6353MAIN.

       >>TURN EC-OO-NULL CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6353SUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6353C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE P6353C.
       PROCEDURE DIVISION.
       SUB-P.
           INVOKE O "PING"
           DISPLAY "SUB CONTINUED"
           GOBACK.
       END PROGRAM P6353SUB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6353C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       PING-P.
           DISPLAY "PINGED".
       END METHOD PING.
       END OBJECT.
       END CLASS P6353C.
*>--- test
*> id: pb1135_invoke_keywordless_expression_argument
*> rules: [GR-14.9.23.4-6, FMT-14.9.23.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1135 - ISO 14.9.23.2 prints BY CONTENT and BY VALUE as OPTIONAL
      *>   over {arithmetic-expression-1 | boolean-expression-1 |
      *>   identifier-5 | literal-2}, so an expression written with no BY is
      *>   a legal INVOKE argument; 14.9.23.4 GR6 a) 2 makes it BY CONTENT.
      *> cite.py --check 14.9.23.4 "If an argument is specified without any
      *>   of the keywords BY REFERENCE, BY CONTENT, or BY VALUE" -> OK
      *>   14.9.23.4 6)
      *> DECISION R59: a keyword-less N + 1 is ONE argument, the
      *>   arithmetic-expression-1 of the format (CALL's twin: CALL SR20 and
      *>   8.7.1 "preceded by a space and followed by a space" make the + the
      *>   binary operator; see pb130_call_format2_bare). The earlier list
      *>   reading (the two arguments N and +1) is gone.
      *> Derivation (N=5, M=7, B1=1100, B2=1010):
      *>   N * 2          -> one argument, +0010
      *>   (N + 1)        -> one argument, +0006
      *>   N + 1          -> one argument, +0006
      *>   N - 1          -> one argument, +0004
      *>   5 + 1          -> one argument (a numeric literal as the left
      *>                     operand), +0006
      *>   N M * 3        -> two arguments N and M * 3 : +0005 +0021
      *>   N M + 1        -> two arguments N and M + 1 : +0005 +0008
      *>   N + 1 M        -> two arguments N + 1 and M : +0006 +0007
      *>   (N + 1) (M - 1)-> +0006 +0006
      *>   B1 B-AND B2    -> one boolean argument, 1000
      *>   B1 B-AND B2 B2 B-OR B1 -> two boolean arguments, 1000 1110
      *>   BY CONTENT N+1 -> +0006 (the spelled form still works)
      *>   BY CONTENT 5 + 1 -> +0006
      *> A SOLE identifier stays identifier-5 (14.9.23.4 GR6 a) 1: it meets
      *>   SR9, so BY REFERENCE): TAKEW's store to its formal reaches N.
       IDENTIFICATION DIVISION.
       CLASS-ID. CPRB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC S9(4) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION USING P.
           DISPLAY "P=" P.
       END METHOD TAKEN.
       METHOD-ID. TAKE2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC S9(4) SIGN IS LEADING SEPARATE.
       01 P2 PIC S9(4) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION USING P1 P2.
           DISPLAY "P1=" P1 " P2=" P2.
       END METHOD TAKE2.
       METHOD-ID. TAKEB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q PIC 1(4).
       PROCEDURE DIVISION USING Q.
           DISPLAY "Q=" Q.
       END METHOD TAKEB.
       METHOD-ID. TAKEB2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q1 PIC 1(4).
       01 Q2 PIC 1(4).
       PROCEDURE DIVISION USING Q1 Q2.
           DISPLAY "Q1=" Q1 " Q2=" Q2.
       END METHOD TAKEB2.
       METHOD-ID. TAKEW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PW PIC S9(4) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION USING PW.
           MOVE 99 TO PW.
       END METHOD TAKEW.
       END OBJECT.
       END CLASS CPRB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1135.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CPRB.
       01 N PIC S9(4) SIGN IS LEADING SEPARATE VALUE 5.
       01 M PIC S9(4) SIGN IS LEADING SEPARATE VALUE 7.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
           INVOKE CPRB "NEW" RETURNING O
           INVOKE O "TAKEN" USING N * 2
           INVOKE O "TAKEN" USING (N + 1)
           INVOKE O "TAKEN" USING N + 1
           INVOKE O "TAKEN" USING N - 1
           INVOKE O "TAKEN" USING 5 + 1
           INVOKE O "TAKE2" USING N M * 3
           INVOKE O "TAKE2" USING N M + 1
           INVOKE O "TAKE2" USING N + 1 M
           INVOKE O "TAKE2" USING (N + 1) (M - 1)
           INVOKE O "TAKEB" USING B1 B-AND B2
           INVOKE O "TAKEB2" USING B1 B-AND B2 B2 B-OR B1
           INVOKE O "TAKEN" USING BY CONTENT N + 1
           INVOKE O "TAKEN" USING BY CONTENT 5 + 1
           INVOKE O "TAKEW" USING N
           DISPLAY "N=" N
           GOBACK.
END PROGRAM PB1135.
*>--- test
*> id: pb5465_invoke_by_phrase_not_transitive
*> rules: [GR-14.9.23.4-6, SR-14.9.23.3-14, FMT-14.9.23.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> PB5465 (re-verdicted: not a defect) - an INVOKE BY phrase governs
      *>   the ONE argument it is written on; it is NOT transitive across
      *>   the keyword-less arguments that follow it, unlike CALL Format 1.
      *> 14.9.23.2: the printed figure (PDF page 681, folio 651) puts the
      *>   ellipsis outside the BY REFERENCE / BY CONTENT / BY VALUE brace
      *>   and inside the USING bracket, with no inner ellipsis: each
      *>   repetition is "[BY phrase] operand".
      *>   cite.py --check "§2023:14.9.23.2" "the ellipsis is INSIDE those
      *>   brackets" -> OK
      *> 14.9.23.3 SR14 "If an argument is specified without any BY phrase,
      *>   BY REFERENCE is implied for that argument when" (cite.py OK) and
      *>   14.9.23.4 GR6 "If an argument is specified without any of the
      *>   keywords BY REFERENCE, BY CONTENT, or BY VALUE, the manner used
      *>   for passing that argument is determined as follows" (cite.py OK):
      *>   GR6 a) 1. a keyword-less identifier meeting SR9/SR10 is passed
      *>   BY REFERENCE to a BY REFERENCE formal; a) 2. a keyword-less
      *>   literal is passed BY CONTENT; b) a keyword-less argument to a
      *>   BY VALUE formal is passed BY VALUE.
      *>   CALL's carry-over, 14.9.4.4 GR5 "Both the BY CONTENT and BY
      *>   REFERENCE phrases are transitive across the parameters that
      *>   follow them" (cite.py OK), is a FORMAT 1 rule; INVOKE has no
      *>   such rule in 2002, 2014 or 2023.
      *> Derivation (G = "ABC123", N = -42; BUMP sets LA to "XYZ" and adds
      *>   1 to LN; SHOWV displays its BY VALUE formal):
      *>   1. USING BY CONTENT G N : G by content, N by reference (GR6 a) 1.)
      *>      -> after: G=ABC123 N=-041
      *>   2. USING BY CONTENT G BY CONTENT N : both by content
      *>      -> after: G=ABC123 N=-041
      *>   3. USING G BY CONTENT N : G by reference, N by content
      *>      -> after: G=XYZ123 N=-041
      *>   4. USING BY REFERENCE G 7 : the literal is keyword-less, so GR6
      *>      a) 2. passes it BY CONTENT; a transitive BY REFERENCE would
      *>      make a literal identifier-3 (SR9 refuses it) -> method shows
      *>      +007 then +008 in its own copy
      *>   5. USING BY CONTENT G V to SHOWV (formal 2 BY VALUE): GR6 b)
      *>      passes V BY VALUE; a transitive BY CONTENT would break SR5 a)
      *>      -> V=+005
      *> Why each leg can fail: a carried BY CONTENT leaves N at -042 in
      *>   leg 1; a carried BY REFERENCE refuses legs 4; a carried BY
      *>   CONTENT refuses leg 5.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB5465C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB5465C.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LA PIC X(3).
          05 LB PIC 9(3).
       01 LN PIC S9(3).
       PROCEDURE DIVISION USING LG LN.
           MOVE "XYZ" TO LA
           DISPLAY "IN LN=" LN
           COMPUTE LN = LN + 1
           DISPLAY "IN LN=" LN
           GOBACK.
       END METHOD BUMP.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LA PIC X(3).
          05 LB PIC 9(3).
       01 LV PIC S9(3) BINARY.
       PROCEDURE DIVISION USING BY REFERENCE LG BY VALUE LV.
           DISPLAY "V=" LV
           GOBACK.
       END METHOD SHOWV.
       END FACTORY.
       END CLASS PB5465C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5465M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB5465C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GA PIC X(3) VALUE "ABC".
          05 GB PIC 9(3) VALUE 123.
       01 N PIC S9(3) VALUE -42.
       01 V PIC S9(3) BINARY VALUE 5.
       PROCEDURE DIVISION.
       P0.
           INVOKE PB5465C "BUMP" USING BY CONTENT G N
           DISPLAY "1 G=" G " N=" N
           INVOKE PB5465C "BUMP" USING BY CONTENT G BY CONTENT N
           DISPLAY "2 G=" G " N=" N
           INVOKE PB5465C "BUMP" USING G BY CONTENT N
           DISPLAY "3 G=" G " N=" N
           MOVE "ABC" TO GA
           INVOKE PB5465C "BUMP" USING BY REFERENCE G 7
           DISPLAY "4 G=" G
           INVOKE PB5465C "SHOWV" USING BY CONTENT G V
           GOBACK.
       END PROGRAM PB5465M.
*>--- test
*> id: pb480_universal_variable_length
*> rules: [GR-14.9.23.4-7]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB480 - a VARIABLE-LENGTH group and a FIXED-LENGTH group crossing an INVOKE through a UNIVERSAL
      *> object reference. 9.3.6 match rule 3 e) lists clauses a group carries none of, so the two groups MATCH;
      *> the bound method's conformance is 14.8.2.2: "If either the formal parameter or the argument is a variable
      *> length group, the formal parameter and the argument shall be compatible, as described in 8.5.1.12,
      *> Variable-length groups" (cite.py --check 14.8.2.2 -> OK 14.8.2.2 2)), and 8.5.1.12.2 / 8.5.1.12.3 make a
      *> dynamic-capacity table correspond to a FIXED table at the same position: "Two tables correspond if at least
      *> one of them is a dynamic-capacity table and they occupy the same relative byte positions within their
      *> groups" (OK 8.5.1.12.2); "If one of the corresponding tables is not a dynamic-capacity table, that table is
      *> treated as though it were a dynamic-capacity table" (OK 8.5.1.12.3). 14.2.3 GR8: the formal "occupies the
      *> same storage area as the argument" (OK 14.2.3 8)), so the method's store is seen by the caller. Before the
      *> fix the universal descriptor of a variable-length group was a signature STRING that no fixed group
      *> equalled, so both invocations ended in EC-OO-METHOD.
      *> DERIVATION:
      *>   TF  VG (HH + 3 dynamic elements AA BB CC) into a fixed formal with OCCURS 3: the formal sees HHAABBCC;
      *>       it stores XX into its second element                    -> TF:HHAABBCC, VG=HHAAXXCC
      *>   TV  FG (hh + aa bb cc, OCCURS 3) into a formal with a dynamic-capacity table: capacity 3, the elements
      *>       aa bb cc; it stores YY into its first element -> TV:hhaabbcc 0000000003, FG=hhYYbbcc
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB480V.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C480V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  USAGE OBJECT REFERENCE.
       01 VG.
          05 VH PIC X(2) VALUE "HH".
          05 VT PIC X(2) OCCURS DYNAMIC CAPACITY IN VCAP FROM 1 TO 5.
       01 FG.
          05 FH PIC X(2) VALUE "hh".
          05 FT PIC X(2) OCCURS 3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE C480V "NEW" RETURNING U
           SET VCAP TO 3
           MOVE "AA" TO VT(1) MOVE "BB" TO VT(2) MOVE "CC" TO VT(3)
           INVOKE U "TF" USING VG
           DISPLAY "VG=" VH VT(1) VT(2) VT(3)
           MOVE "aa" TO FT(1) MOVE "bb" TO FT(2) MOVE "cc" TO FT(3)
           INVOKE U "TV" USING FG
           DISPLAY "FG=" FG
           DISPLAY "END".
           STOP RUN.
       END PROGRAM PB480V.

       IDENTIFICATION DIVISION.
       CLASS-ID. C480V INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF.
          05 LH PIC X(2).
          05 LT PIC X(2) OCCURS 3.
       PROCEDURE DIVISION USING LF.
           DISPLAY "TF:" LF
           MOVE "XX" TO LT(2).
       END METHOD TF.
       METHOD-ID. TV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV.
          05 LH2 PIC X(2).
          05 LT2 PIC X(2) OCCURS DYNAMIC CAPACITY IN LCAP FROM 1 TO 5.
       PROCEDURE DIVISION USING LV.
           DISPLAY "TV:" LH2 LT2(1) LT2(2) LT2(3) " " LCAP
           MOVE "YY" TO LT2(1).
       END METHOD TV.
       END OBJECT.
       END CLASS C480V.
*>--- test
*> id: w68r-pb1138-method-external-below-2023
*> rules: [GR-14.9.23.4-7]
*> portable: unverified
*>---
*> kb/Work PB1138 - the edition floor of the positive golden
*> 2023/w68r_pb1138_method_external_check: a method activation's external-item
*> check (ISO 14.9.23.4 GR7 d) raises the EC-EXTERNAL family, which is new in
*> COBOL-2023 (Annex E.2 item 9) - enabling it by >>TURN at 2002/2014 is COBOL0878,
*> never a silent no-op. (At --std 85 the >>TURN directive and the OO facility are
*> refused first, COBOL0900.)
      >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W68RNEG2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W68RNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE W68RNC.
       01 EXX PIC X(8) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W68RNC "NEW" RETURNING O1.
           INVOKE O1 "PEEK".
           STOP RUN.
       END PROGRAM W68RNEG2.
       IDENTIFICATION DIVISION.
       CLASS-ID. W68RNC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXX PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       METHOD-ID. PEEK.
       PROCEDURE DIVISION.
       P.
           DISPLAY EXX.
       END METHOD PEEK.
       END OBJECT.
       END CLASS W68RNC.
*>--- test
*> id: w68r_pb1138_method_external_check
*> rules: [GR-14.9.23.4-7]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1138 - a METHOD activation checks external items (ISO 14.9.23.4
      *> GR7 d): 14.8.4.3 -> 13.18.22 GR6, EC-EXTERNAL-FORMAT-CONFLICT). The program
      *> describes EXX as 8 bytes and EXY as 3; class W68RC1's object data describes EXX
      *> as 4 bytes and its factory data EXY as 2. Checking is enabled in both the
      *> activating statement and the activated method (14.8.4.1), so each invocation
      *> of a W68RC1 method - typed, through a universal reference, and a factory
      *> method - "is not successful": the method never runs, the condition reaches the
      *> declarative, and RESUME AT NEXT STATEMENT continues. Class W68RC2 has the same
      *> nonconforming EXX, but EC-EXTERNAL-FORMAT-CONFLICT is turned OFF before its
      *> method, so checking is not enabled in the activated method and it runs.
      >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W68RP2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W68RC1
           CLASS W68RC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O1 USAGE OBJECT REFERENCE W68RC1.
       01 O2 USAGE OBJECT REFERENCE W68RC2.
       01 U USAGE OBJECT REFERENCE.
       01 EXX PIC X(8) EXTERNAL.
       01 EXY PIC X(3) EXTERNAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-EXTERNAL-FORMAT-CONFLICT.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "ABCDEFGH" TO EXX.
           MOVE "XYZ" TO EXY.
           INVOKE W68RC1 "NEW" RETURNING O1.
           INVOKE W68RC2 "NEW" RETURNING O2.
           DISPLAY "TYPED".
           INVOKE O1 "PEEK".
           DISPLAY "UNIVERSAL".
           SET U TO O1.
           INVOKE U "PEEK".
           DISPLAY "FACTORY".
           INVOKE W68RC1 "FPEEK".
           DISPLAY "NOT-IN-METHOD".
           INVOKE O2 "PEEK".
           DISPLAY "AFTER".
           STOP RUN.
       END PROGRAM W68RP2.
       IDENTIFICATION DIVISION.
       CLASS-ID. W68RC1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXY PIC X(2) EXTERNAL.
       PROCEDURE DIVISION.
       METHOD-ID. FPEEK.
       PROCEDURE DIVISION.
       FP.
           DISPLAY "C1 FACTORY METHOD " EXY.
       END METHOD FPEEK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXX PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       METHOD-ID. PEEK.
       PROCEDURE DIVISION.
       P.
           DISPLAY "C1 METHOD " EXX.
       END METHOD PEEK.
       END OBJECT.
       END CLASS W68RC1.
      >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING OFF
       IDENTIFICATION DIVISION.
       CLASS-ID. W68RC2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXX PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
       METHOD-ID. PEEK.
       PROCEDURE DIVISION.
       P.
           DISPLAY "C2 METHOD " EXX.
       END METHOD PEEK.
       END OBJECT.
       END CLASS W68RC2.
