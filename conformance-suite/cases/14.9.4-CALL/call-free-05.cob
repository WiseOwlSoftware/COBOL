*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb132-call-as-nested-in-function
*> rules: [SR-14.9.4.3-13]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR13: the NESTED phrase may be specified only in a program definition - a function
      *> definition contains no programs (kb/Work PB132; the old binder bound it clean).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB132F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R PIC 9(4).
       PROCEDURE DIVISION RETURNING L-R.
       P.
           CALL "X" AS NESTED
           MOVE 1 TO L-R
           GOBACK.
       END FUNCTION PB132F.
*>--- test
*> id: pb132-call-as-nested-in-method
*> rules: [SR-14.9.4.3-13]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR13's OTHER context arm: a METHOD definition is not a program definition either
      *> (the function arm is pb132-call-as-nested-in-function; one predicate, both contexts).
       IDENTIFICATION DIVISION.
       CLASS-ID. CPB132M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPB132M.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P.
           CALL "X" AS NESTED
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS CPB132M.
*>--- test
*> id: pb609-call-restricted-program-pointer-signature
*> rules: [SR-14.9.4.3-14]
*> portable: unverified
*>---
      *> kb/Work PB609. ISO 14.9.4.3 SR14: "If identifier-1 references a restricted program-pointer, the signature of
      *> the program-prototype specified in the definition of that pointer shall be the same as the signature of
      *> program-prototype-name-1." PP is restricted to PBT609A, whose one formal is PIC 9(4), and the CALL's AS phrase
      *> names PBT609C, whose formal is PIC X(4): the two signatures differ (8.13: a signature includes "the
      *> description of the parameters of the source unit, if any, and the manner of receiving parameters"), so the
      *> CALL is refused COBOL2936. The same-signature spelling is the positive golden
      *> 2002/pb609_call_restricted_program_pointer.
      *> Refused from 2014, where the rule is §2014:14.9.4.2 SR14 (kb/Work PB5714): COBOL-2002 states no such rule, only
      *> that "program-prototype-name-1, or the program prototype specified in the definition of identifier-1 if it is
      *> defined as a restricted program-pointer, is used to determine the characteristics of the called program"
      *> (§2002:14.8.4.3 GR7), so the same CALL compiles there (2002 witness:
      *> 14.8.4@2002-CALL-STATEMENT/g2002-call-restricted-pointer-as-other-prototype).
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609A IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT609A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609C IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Z PIC X(4).
       PROCEDURE DIVISION USING L-Z.
       END PROGRAM PBT609C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB609N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBT609A
           PROGRAM PBT609C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO PBT609A.
       01 PP TYPE PPT.
       01 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM PBT609A
           CALL PP AS PBT609C USING WS-X
           STOP RUN.
       END PROGRAM PB609N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609A.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PBT609A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609C.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Z PIC X(4).
       PROCEDURE DIVISION USING L-Z.
           GOBACK.
       END PROGRAM PBT609C.
*>--- test
*> id: pb609_call_restricted_program_pointer
*> rules: [SR-14.9.4.3-14]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB609 -- ISO 14.9.4.3 SR14, the CALL side of the restricted program-pointer.
      *> 13.18.60.4 GR25: "A restricted program-pointer shall contain only the predefined address NULL or the
      *> address of a program with the same signature as that identified by the specified program-prototype-name."
      *> 14.9.4.3 SR14 (Format 2, CALL identifier-1 AS program-prototype-name-1): "If identifier-1 references a
      *> restricted program-pointer, the signature of the program-prototype specified in the definition of that
      *> pointer shall be the same as the signature of program-prototype-name-1."
      *> PPT is restricted to PBT609A (one BY REFERENCE numeric PIC 9(4) formal). PBT609B has the same signature
      *> (its formal differs only in name), so `CALL PP AS PBT609B` is legal and 14.9.4.4 GR3 b) locates the program
      *> by the pointer's content -- PBT609A -- while 14.9.4.4 GR7 takes the characteristics from the prototype. The
      *> argument is checked against that signature (14.9.4.3 SR25 -> 14.8.2). A pointer restricted to one
      *> signature and a CALL naming another is the negative pb609-call-restricted-program-pointer-signature.
      *> EXPECTED OUTPUT: "A 0042" twice -- once through AS PBT609A and once through AS PBT609B, both reaching the
      *> program PP holds.
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609A IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT609A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609B IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
       END PROGRAM PBT609B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB609OK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PBT609A
           PROGRAM PBT609B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO PBT609A.
       01 PP TYPE PPT.
       01 WS-N PIC 9(4) VALUE 0042.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM PBT609A
           CALL PP AS PBT609A USING WS-N
           CALL PP AS PBT609B USING WS-N
           STOP RUN.
       END PROGRAM PB609OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609A.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           DISPLAY "A " L-X
           GOBACK.
       END PROGRAM PBT609A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT609B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
           DISPLAY "B " L-Y
           GOBACK.
       END PROGRAM PBT609B.
*>--- test
*> id: pb131-as-nested-identifier
*> rules: [SR-14.9.4.3-15]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR15 sentence 1: if the NESTED phrase is specified, literal-1 shall be specified.
      *> An identifier target cannot name a contained program at compile time (kb/Work PB131 pinned the
      *> long-enforced check; the diagnostic moved off the 0899 staging code to COBOL1676).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB131NI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NAME PIC X(8) VALUE "INNER".
       PROCEDURE DIVISION.
       MAIN.
           CALL W-NAME AS NESTED
           STOP RUN.
      *> a contained program exists, so only the identifier spelling is at fault
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER-P.
       PROCEDURE DIVISION.
       P.
           EXIT PROGRAM.
       END PROGRAM INNER-P.
       END PROGRAM PB131NI.
*>--- test
*> id: pb131-as-nested-scope
*> rules: [SR-14.9.4.3-15, GR-14.9.4.4-6]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR15 sentence 2: the AS NESTED literal shall name a program contained directly within
      *> the calling program, or a visible COMMON program. The old binder bound the NESTED flag, DISCARDED
      *> it, and let the runtime resolve any outermost program (kb/Work PB131) — the scope is now a bind-time
      *> check over the same 10.7.2 visibility the formal-mode lookup rides.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB131NG.
       PROCEDURE DIVISION.
       MAIN.
           CALL "NOWHERE" AS NESTED
           STOP RUN.
*>--- test
*> id: pb46_call_format2_as_nested
*> rules: [SR-14.9.4.3-15, SR-14.9.4.3-17, GR-14.9.4.4-2, GR-14.9.4.4-6, GR-14.9.4.4-8, FMT-14.9.4.2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO 14.9.4.2 Format 2 (program-prototype CALL):
      *>   CALL { identifier-1 | literal-1 } AS { NESTED | program-prototype-name-1 }
      *> The AS phrase is a SYNTACTIC discriminator - Format 1 has no AS at all -
      *> and its absence from the grammar is why Format 2 was unreachable.
      *>
      *> ⛔ PB46's NOTE HAD THIS WRONG. It asserted "the formats are NOT
      *> distinguishable at parse time ... what selects Format 2 is whether the
      *> called name resolves to a program-prototype - a SEMANTIC question", and
      *> concluded the whole CALL half was blocked on the P13 prototype registry.
      *> Reading the RENDERED general format refutes both halves of that: the AS
      *> phrase decides it syntactically, and its NESTED arm needs no registry.
      *>
      *> The brace has two arms with DIFFERENT dependencies:
      *>   AS NESTED             14.9.4.3 SR13/SR15 - a COMMON or directly
      *>                         contained program, named by literal-1. Here.
      *>   AS prototype-name     SR16 - requires a PROGRAM specifier in the
      *>                         REPOSITORY paragraph (12.3.8.2), which the
      *>                         grammar has no entry for. Still P13; the
      *>                         negative fixture pins that it says so by name.
      *>
      *> AND FORMAT 2 IS WHAT MAKES THE EXPRESSION OPERAND LEGAL. Format 1's
      *> BY CONTENT is `{ identifier-2 } ...` and nothing else; Format 2's adds
      *> arithmetic-expression-1. Assertion 5 is the one that could not be
      *> written before, and pb46-call-format1-content-expression pins that the
      *> same operand stays illegal without the AS phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB46CALLF2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
      *> 1-2 - Format 1 controls: the bare and BY CONTENT identifier forms, which
      *> must be untouched by a change that widens the shared callByContent rule.
           CALL "PB46IN" USING N.
           CALL "PB46IN" USING BY CONTENT N.
      *> 3 - Format 2 with the same identifier operand.
           CALL "PB46IN" AS NESTED USING BY CONTENT N.
      *> 4 - Format 2 with a literal operand.
           CALL "PB46IN" AS NESTED USING BY CONTENT 42.
      *> 5 - THE SUBJECT: arithmetic-expression-1 under Format 2's BY CONTENT.
           CALL "PB46IN" AS NESTED USING BY CONTENT (N + 1).
           CALL "PB46IN" AS NESTED USING BY CONTENT N * 2 - 3.
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB46IN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC S9(4).
       PROCEDURE DIVISION USING P.
       M.
           DISPLAY "GOT " P.
       END PROGRAM PB46IN.
       END PROGRAM PB46CALLF2.
*>--- test
*> id: pb131_gr9_formal_mode
*> rules: [SR-14.9.4.3-15, SR-14.9.4.3-19, SR-14.9.4.3-20, GR-14.9.4.4-6, GR-14.9.4.4-9]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB131 — Format 2's keyword-less argument takes its mode from the CORRESPONDING FORMAL
      *> (ISO 14.9.4.4 GR9 a)1 — GR5's transitivity is printed under FORMAT 1 and names only BY REFERENCE
      *> and BY CONTENT). Here `USING BY VALUE A B` against `USING BY VALUE LA BY REFERENCE LB`: B's formal
      *> is BY REFERENCE, so the callee's MOVE into LB is VISIBLE to the caller — B=0005. The old single
      *> transitive mode passed B detached BY VALUE and the writeback was lost (B stayed 0, silently, on
      *> conforming source). The formal lookup rides the bind-time AS NESTED callee table, which also
      *> enforces SR15's scope (negative pb131-as-nested-scope).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB131GM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(4) VALUE 5.
       01 B PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING BY VALUE A B
           DISPLAY "B=" B
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC 9(4).
       01 LB PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE LA BY REFERENCE LB.
       M1.
           MOVE LA TO LB
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB131GM.
*>--- test
*> id: pb46-call-as-prototype-name
*> rules: [SR-14.9.4.3-16, FMT-14.9.4.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 14.9.4.3 syntax rule 16: "Program-prototype-name-1 shall be
      *> specified in a program-specifier in the REPOSITORY paragraph." This source
      *> writes `AS MY-PROTO` with no REPOSITORY paragraph at all, so MY-PROTO is
      *> neither a 12.3.8.2 program-specifier name nor - 8.4.6.8's only other
      *> spelling - the program-name of a containing program definition.
      *>
      *> It is a PERMANENT conformance rejection, not staged non-support: the
      *> program-specifier is accepted (kb/Work PB237) and the registry resolves it,
      *> so a name that is absent from it is a syntax-rule violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB46ASPROTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" AS MY-PROTO USING BY CONTENT N.
           STOP RUN.
*>--- test
*> id: pb613_gr8_one_reduction
*> rules: [SR-14.9.4.3-17, GR-14.9.4.4-8, GR-14.9.4.4-9, GR-14.9.23.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB613 / PB3101 - an activation argument's parse node is reduced ONCE, by 14.9.4.4 GR8 (CALL)
      *> and its INVOKE twin 14.9.23.4 GR4, before its shape is dispatched. In each statement below the LAST
      *> argument is a boolean expression, so the parser's look-ahead puts the earlier keyword-less argument in
      *> a boolean node too; GR8 makes it the identifier or literal it consists of all the same:
      *>  G1 CALL ... USING N B1 B-AND B2: N is identifier-2 and meets Syntax rule 3, and the formal is
      *>     BY REFERENCE, so GR9 a) 1. assumes BY REFERENCE; the callee's MOVE 42 reaches N, "N=0042".
      *>     (The keyword-less boolean arm used to pass N BY CONTENT: "N=0001".)
      *>  G2 CALL ... USING 5 B1 B-AND B2 into a BY VALUE formal: 5 is literal-2, and GR9 b) assumes BY
      *>     VALUE, "X=0005".
      *>  G3 CALL ... USING "AB" B1 B-AND B2 into a PIC XX formal: literal-2 BY CONTENT, "Q=AB".
      *>  G4 the G1 shape through INVOKE (14.9.23.4 GR6 a) 1.): "N=0042".
      *>  G5 INVOKE ... USING 7 "AB" N3 with formals PIC 9, PIC XX, PIC 9(4) and N3 = 5: "7AB0005".
      *>  Y is B1 B-AND B2 = 1100 B-AND 1010 = "1000" (8.8.2).
      *> cite.py --check 14.9.4.4 "An argument that consists merely of a single identifier or literal is
      *>   regarded as an identifier or literal rather than an arithmetic or boolean expression"
      *>   -> OK 14.9.4.4 8)
      *> cite.py --check 14.9.23.4 (the same sentence) -> OK 14.9.23.4 4)
      *> cite.py --check 14.9.4.4 "if the argument meets the requirements of Syntax rule 3, BY REFERENCE is
      *>   assumed" -> OK 14.9.4.4 9) a) 1.
      *> cite.py --check 14.9.4.4 "When the BY VALUE phrase is specified or implied for the corresponding
      *>   formal parameter, BY VALUE is assumed" -> OK 14.9.4.4 9) b)
      *> cite.py --check 14.9.23.4 "if the argument meets the requirements of Syntax rules 9 and 10, BY
      *>   REFERENCE is assumed" -> OK 14.9.23.4 6)
       IDENTIFICATION DIVISION.
       CLASS-ID. K613G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K613G.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 Y PIC 1(4).
       PROCEDURE DIVISION USING X Y.
           DISPLAY "G4 Y=" Y
           MOVE 42 TO X
           GOBACK.
       END METHOD MR.
       METHOD-ID. MT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 9.
       01 Q PIC XX.
       01 R PIC 9(4).
       PROCEDURE DIVISION USING P Q R.
           DISPLAY "G5 " P Q R
           GOBACK.
       END METHOD MT.
       END FACTORY.
       END CLASS K613G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P613G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K613G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) VALUE 1.
       01 N2 PIC 9(4) VALUE 1.
       01 N3 PIC 9(4) VALUE 5.
       01 B1 PIC 1(4) VALUE B"1100".
       01 B2 PIC 1(4) VALUE B"1010".
       PROCEDURE DIVISION.
           CALL "S613R" AS NESTED USING N B1 B-AND B2
           DISPLAY "G1 N=" N
           CALL "S613V" AS NESTED USING 5 B1 B-AND B2
           CALL "S613L" AS NESTED USING "AB" B1 B-AND B2
           INVOKE K613G "MR" USING N2 B1 B-AND B2
           DISPLAY "G4 N=" N2
           INVOKE K613G "MT" USING 7 "AB" N3
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S613R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4).
       01 Y PIC 1(4).
       PROCEDURE DIVISION USING X Y.
           DISPLAY "G1 Y=" Y
           MOVE 42 TO X
           GOBACK.
       END PROGRAM S613R.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S613V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9(4) BINARY.
       01 Y PIC 1(4).
       PROCEDURE DIVISION USING BY VALUE X BY REFERENCE Y.
           DISPLAY "G2 X=" X " Y=" Y
           GOBACK.
       END PROGRAM S613V.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S613L.
       DATA DIVISION.
       LINKAGE SECTION.
       01 Q PIC XX.
       01 Y PIC 1(4).
       PROCEDURE DIVISION USING Q Y.
           DISPLAY "G3 Q=" Q " Y=" Y
           GOBACK.
       END PROGRAM S613L.
       END PROGRAM P613G.
*>--- test
*> id: pb238_call_sr20_object_property
*> rules: [SR-14.9.4.3-17, SR-14.9.4.3-20]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB238 - ISO 14.9.4.3 SR20's carve-out, the leg that had no arm at all: "BY CONTENT shall
      *> not be omitted when identifier-4 is an identifier that is permitted as a receiving operand, EXCEPT
      *> that BY CONTENT may be omitted when identifier-4 is an object property."
      *> EXPECTED VALUES, DERIVED:
      *>  IN=00100 - 14.9.4.4 GR9 a)'s test is SYNTAX RULE 3 ("an address-identifier or a data item defined
      *>    in the file, working-storage, local-storage, or linkage section"). An object property is none of
      *>    those, so a)1 does not apply and a)2 assumes BY CONTENT; 8.4.3.9.4 GR1/GR2 then make the sending
      *>    occurrence a GET, which yields the declared VALUE 100 through the PIC 9(5) formal.
      *>  AFTER=00100 - 14.2.3 GR9 allocates the BY CONTENT record so that it "does not occupy the same
      *>    storage area as the argument", and SR17 makes identifier-4 a SENDING operand, so the callee's
      *>    MOVE 777 reaches only that record. The property's SET accessor is NOT invoked. Before PB238 the
      *>    bare argument bound BY REFERENCE, BoundStores classified the occurrence ReadWrite, and the SET
      *>    ran: this same source printed AFTER=00777 (measured, by disabling the arm and rebuilding).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238PRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPB238P
           PROPERTY BAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE CPB238P.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CPB238P "NEW" RETURNING A
           CALL "PB238PS1" AS NESTED USING BAL OF A
           DISPLAY "AFTER=" BAL OF A
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238PS1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 9(5).
       PROCEDURE DIVISION USING BY REFERENCE LB.
       M1.
           DISPLAY "IN=" LB
           MOVE 777 TO LB
           GOBACK.
       END PROGRAM PB238PS1.
       END PROGRAM PB238PRP.

       IDENTIFICATION DIVISION.
       CLASS-ID. CPB238P INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS CPB238P.
*>--- test
*> id: pb238_call_format2_operands
*> rules: [SR-14.9.4.3-17, SR-14.9.4.3-23, GR-14.9.4.4-8, GR-14.9.4.4-9]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB238 - ISO 14.9.4.4 GR8: "An argument that consists merely of a single identifier or
      *> literal is regarded as an identifier or literal rather than an arithmetic or boolean expression."
      *> ONE reduction, every Format-2 argument spelling, plus the two channels that had no arm at all.
      *> EXPECTED VALUES, DERIVED:
      *>  S1 (twice) - F is FLOAT-LONG 1.5. GR8 makes the bare `F` identifier-4, NOT arithmetic-expression-1;
      *>    `F + 0` IS arithmetic-expression-1. Both cross to a BY VALUE `PIC S9(3)V99` formal, where
      *>    14.2.3 GR10 makes the transfer "a COMPUTE statement without the ROUNDED phrase" => +001.50.
      *>    MOVE to PIC ZZ9.99 suppresses the two leading zeros => "  1.50". THE TWO SPELLINGS MUST AGREE:
      *>    before this fix BOTH were narrowed to the integer lane at the CALLER and arrived as 001.00.
      *>  S3 - K CONSTANT AS 42 substitutes the literal 42 (13.10.4 GR1/GR2), so `USING K` is a
      *>    bare literal-2 (GR8; the admission is 13.10.3 SR2 - a constant-name "may be used anywhere that a
      *>    format specifies a literal"). A literal never meets 14.9.4.3 SR3, so 14.9.4.4 GR9 a)2 assumes
      *>    BY CONTENT; 14.2.3 GR9's allocated record takes the formal's own description with the argument as
      *>    a COMPUTE sending operand => +0042; MOVE to PIC ZZZ9 => "  42". It used to draw COBOL1548
      *>    ("constant-name shall not be specified as a receiving operand") - legal source, refused.
      *>  S4 - boolean-expression-1, the third of SR17's operand set. B"1100" B-AND B"1010" is bit-wise
      *>    conjunction (8.8.2) => B"1000"; 8.8.2 rule 10 fixes the value length at the largest boolean
      *>    ITEM referenced (4), and the formal is PIC 1(4), so DISPLAY shows "1000". The whole channel
      *>    used to be refused outright at bind.
      *>  S6 - `USING "AB" B1 B-AND B2` is TWO arguments, and the first one lands in a booleanExpression
      *>    node on the SECOND one's B-operator (the {boolExprAhead()}? predicate's scan runs to the
      *>    statement's period). GR8 reduces it back: an operator-free booleanExpression IS its bare
      *>    valueOperand, whose two legs are `arithmeticExpression | nonNumericLiteral` - so "AB" is
      *>    literal-2 and crosses to the PIC X(2) formal => "AB", beside B"1000" for the second. Recovering
      *>    only the arithmetic leg left the literal classified as nothing and staged a RUN-TIME
      *>    NotImplemented ("CALL USING argument '\"AB\"'") on conforming source.
      *>  S5 - `USING 7` with a BY VALUE formal: 14.9.4.4 GR9 b) assumes BY VALUE (the mode is derived from
      *>    the formal, not left to the copy-out), 14.9.4.3 SR23 is satisfied because 7 is a numeric
      *>    literal, and GR10's COMPUTE gives +0007; MOVE to PIC ZZZ9 => "   7".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238OPS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-LONG VALUE 1.5.
       01 K CONSTANT AS 42.
       01 B1 PIC 1(4) USAGE BIT VALUE B"1100".
       01 B2 PIC 1(4) USAGE BIT VALUE B"1010".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB238S1" AS NESTED USING BY VALUE F
           CALL "PB238S1" AS NESTED USING BY VALUE F + 0
           CALL "PB238S3" AS NESTED USING K
           CALL "PB238S4" AS NESTED USING BY CONTENT B1 B-AND B2
           CALL "PB238S5" AS NESTED USING 7
           CALL "PB238S6" AS NESTED USING "AB" B1 B-AND B2
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238S1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC ZZ9.99.
       LINKAGE SECTION.
       01 LN1 PIC S9(3)V99.
       PROCEDURE DIVISION USING BY VALUE LN1.
       M1.
           MOVE LN1 TO R
           DISPLAY "S1=" R
           GOBACK.
       END PROGRAM PB238S1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238S3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R3 PIC ZZZ9.
       LINKAGE SECTION.
       01 LK PIC S9(4).
       PROCEDURE DIVISION USING BY REFERENCE LK.
       M3.
           MOVE LK TO R3
           DISPLAY "S3=" R3
           GOBACK.
       END PROGRAM PB238S3.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238S4.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION USING BY REFERENCE LB.
       M4.
           DISPLAY "S4=" LB
           GOBACK.
       END PROGRAM PB238S4.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238S5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R5 PIC ZZZ9.
       LINKAGE SECTION.
       01 L5 PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE L5.
       M5.
           MOVE L5 TO R5
           DISPLAY "S5=" R5
           GOBACK.
       END PROGRAM PB238S5.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238S6.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LT PIC X(2).
       01 LB6 PIC 1(4) USAGE BIT.
       PROCEDURE DIVISION USING BY REFERENCE LT LB6.
       M6.
           DISPLAY "S6=" LT " " LB6
           GOBACK.
       END PROGRAM PB238S6.
       END PROGRAM PB238OPS.
