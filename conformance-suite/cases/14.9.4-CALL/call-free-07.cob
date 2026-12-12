*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb132-call-byvalue-implied-class
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR22's OTHER arm: "identifier-4 OR ITS CORRESPONDING FORMAL PARAMETER is specified
      *> with a BY VALUE phrase" - the keyword-less argument's formal is BY VALUE (GR9 b), so the class
      *> screen applies to the alphanumeric argument even though no BY VALUE is written (kb/Work PB132).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N9.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AX PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING AX
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE LV.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB132N9.
*>--- test
*> id: pb132-call-byvalue-index-name
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR22: a BY VALUE operand shall be of class numeric, object, or pointer. An
      *> index-name is class index (8.5.2.1 Table 2's own row) - it bound to BoundIndexRef and slipped
      *> the screen's BoundNumRef guard (kb/Work PB132).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          02 E PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING BY VALUE IX
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(9) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE LV.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB132N8.
*>--- test
*> id: pb4431-call-by-value-operand-quoted-as-written
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
      *> kb/Work PB4431 - ISO 14.9.4.3 SR22: "If identifier-4 or its corresponding formal parameter is specified with a
      *> BY VALUE phrase, identifier-4 shall be of class numeric, object, or pointer." A PIC X(4) item written
      *> qualified (A OF G) is refused, and the diagnostic quotes the operand as the program wrote it, qualifier and
      *> spaces included: 'A OF G'. Fails if the CALL is accepted, or the operand is quoted glued ('AOFG').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4431EXPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(4).
          05 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING BY VALUE A OF G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE LV.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB4431EXPL.
*>--- test
*> id: pb4431-call-implied-by-value-operand-quoted-as-written
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
      *> kb/Work PB4431 - ISO 14.9.4.3 SR22's other arm: "identifier-4 or its corresponding formal parameter is specified
      *> with a BY VALUE phrase" - the keyword-less qualified argument (A OF G) meets a BY VALUE formal, so it is screened
      *> for class and refused (alphanumeric), and the diagnostic quotes it as written: 'A OF G'. Fails if the CALL is
      *> accepted, or the operand is quoted glued ('AOFG').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4431BARE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(4).
          05 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING A OF G
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4) USAGE BINARY.
       PROCEDURE DIVISION USING BY VALUE LV.
       P.
           GOBACK.
       END PROGRAM S1.
       END PROGRAM PB4431BARE.
*>--- test
*> id: pb6-call-by-value-alphanumeric
*> rules: [SR-14.9.4.3-22]
*> portable: unverified
*>---
*> ISO 14.9.4.3 SR22 - "If identifier-4 or its corresponding formal parameter is specified with a BY VALUE
*> phrase, identifier-4 shall be of class numeric, object, or pointer." GnuCOBOL accepts an alphanumeric
*> operand as an extension and silently assumes BY CONTENT - a DIFFERENT passing mode from the one written.
*> Surfaced by the pre-merge differential: this was already rejected, but by DA6's 8.8.1.1 ARITHMETIC screen,
*> because the grammar production is named arithmeticExpression. Right verdict, wrong rule quoted.
*> (BY VALUE is a COBOL-2002 introduction, so 85 rejects this earlier for a different reason.)
*> PROG2 is CONTAINED because AS NESTED requires it - 14.9.4.3 SR15 sentence 2 fires first otherwise (PB131).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB6BYVALUE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(4).
PROCEDURE DIVISION.
MAIN.
    CALL "PROG2" AS NESTED USING BY VALUE X END-CALL.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PROG2.
DATA DIVISION.
LINKAGE SECTION.
01 L-X PIC X(4).
PROCEDURE DIVISION USING L-X.
P.
    EXIT PROGRAM.
END PROGRAM PROG2.
END PROGRAM NEGPB6BYVALUE.
*>--- test
*> id: pb238-by-value-formal-derived-literal
*> rules: [SR-14.9.4.3-23]
*> portable: unverified
*>---
*> ISO 14.9.4.3 SR23's SECOND subject (kb/Work PB238): "...or its corresponding formal parameter is
*> specified with the BY VALUE phrase". Here the argument carries NO phrase at all - 14.9.4.4 GR9 b)
*> derives BY VALUE from the corresponding formal - so SR23 governs a literal-2 the source never marked.
*> This leg was doubly unreachable before PB238: the bare literal arm hard-coded BY CONTENT (the VALUE
*> outcome happened by the copy-out skip, not by GR9 b)'s mechanism), and nothing consulted the formal's
*> declared mode. The constant-name spelling is the same rule: 13.10.4 GR1 makes K substitute the
*> alphanumeric literal "XY" and GR2 gives it that literal's class, so SR23 screens the SUBSTITUTED
*> literal, never the name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT AS "XY".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB238N2S" AS NESTED USING K
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238N2S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE LX.
       M1.
           GOBACK.
       END PROGRAM PB238N2S.
       END PROGRAM PB238N2.
*>--- test
*> id: pb238-by-value-nonnumeric-literal
*> rules: [SR-14.9.4.3-23]
*> portable: unverified
*>---
*> ISO 14.9.4.3 SR23 (kb/Work PB238; COBOL1762's witness): "If literal-2 or its corresponding formal
*> parameter is specified with the BY VALUE phrase, literal-2 shall be a numeric literal." The verdict was
*> already right and it named no rule: `callByValue : BY VALUE arithmeticExpression` and the expression
*> spine bottoms out at `numericLiteral | ZERO_ARITH | functionCall | dataReference | ( ... )`, so this
*> source died at a raw ANTLR "no viable alternative" with no COBOL#### code and no citation. The grammar
*> now admits the `literal` alternative the printed 14.9.4.2 Format-2 figure prints as literal-2, purely so
*> the compiler delivers SR23's verdict itself. Rejected at 2002+ because BY VALUE is a COBOL-2002
*> introduction: below it the CALL BY VALUE phrase draws its own edition gate (COBOL0900) instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238N1.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB238N1S" AS NESTED USING BY VALUE "ABC"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB238N1S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC S9(4).
       PROCEDURE DIVISION USING BY VALUE LX.
       M1.
           GOBACK.
       END PROGRAM PB238N1S.
       END PROGRAM PB238N1.
*>--- test
*> id: pb133-arg-count
*> rules: [SR-14.9.4.3-25]
*> portable: unverified
*>---
      *> ISO 14.8.2.1: the argument count shall equal the formal-parameter count, except trailing OPTIONAL
      *> formals omitted - four arguments against three formals is a bind-time diagnostic under AS NESTED
      *> (the dynamic Format-1 count check is EC-PROGRAM-ARG-MISMATCH at activation, wave C2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OM1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN.
           CALL "S1" AS NESTED USING W-A OMITTED W-A W-A
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       01 L-C PIC 9(4).
       PROCEDURE DIVISION USING L-A OPTIONAL L-B OPTIONAL L-C.
       P.
           IF L-B IS OMITTED DISPLAY "B-OMITTED" END-IF
           IF L-C IS OMITTED DISPLAY "C-OMITTED" END-IF
           IF L-A IS NOT OMITTED DISPLAY "A=" L-A END-IF
           GOBACK.
       END PROGRAM S1.
       END PROGRAM OM1.
*>--- test
*> id: pb165-content-nonconforming
*> rules: [SR-14.9.4.3-25, GR-14.9.4.4-3]
*> portable: unverified
*>---
*> kb/Work PB165 - ISO 14.8.2.3.3 rule 2a, the BY CONTENT arm of the Format-2 CALL conformance dispatch,
*> which had no arm at all. 14.9.4.3 SR25 imports "the rules for conformance specified in 14.8.2,
*> Parameters"; 14.8.2.3.3 rule 2a says that for a NUMERIC formal "the conformance rules are the same as
*> for a COMPUTE statement with the argument as the sending operand and the corresponding formal parameter
*> as the receiving operand", and a COMPUTE's sending operand is an arithmetic expression - a category
*> ALPHANUMERIC argument satisfies no such rule. Measured on the pre-fix tree: this program compiled clean
*> and printed LA=0000, a wrong answer with no diagnostic, because CobolArgAdapt's converting view read
*> "ABCD" through the formal's zoned numeric profile. The BY REFERENCE sibling of this dispatch had been
*> checked since PB133; this is the other arm.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. PB165N.
 DATA DIVISION.
 WORKING-STORAGE SECTION.
 01 A PIC X(4) VALUE "ABCD".
 PROCEDURE DIVISION.
 MAIN.
     CALL "PB165NS" AS NESTED USING BY CONTENT A
     STOP RUN.
 IDENTIFICATION DIVISION.
 PROGRAM-ID. PB165NS.
 DATA DIVISION.
 LINKAGE SECTION.
 01 LA PIC 9(4).
 PROCEDURE DIVISION USING LA.
 M1.
     DISPLAY "LA=" LA
     GOBACK.
 END PROGRAM PB165NS.
 END PROGRAM PB165N.
*>--- test
*> id: pb165_content_conformance
*> rules: [SR-14.9.4.3-25, GR-14.9.4.4-3, GR-14.9.4.4-6]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB165 - ISO 14.8.2.3.3, ELEMENTARY ITEMS PASSED BY CONTENT OR BY VALUE, reached from a
      *> Format-2 CALL through 14.9.4.3 SR25 ("the rules for conformance specified in 14.8.2, Parameters and
      *> 14.8.3, Returning items"). Rule 2 is the regime a NESTED call runs in, and it selects the rule by the
      *> FORMAL's shape: 2a COMPUTE for a numeric formal, 2b SET for an index item, 2c ANY LENGTH, 2d MOVE
      *> otherwise. Before PB165 the CALL lane had NO by-content screen at all and CobolArgAdapt's converting
      *> views silently adapted whatever arrived - so this golden pins the CONFORMING crossings, i.e. that the
      *> new screen admits every pairing the rule admits (its refusals are pb165-content-nonconforming).
      *>   N1  rule 2a - numeric argument into a numeric formal: COMPUTE rules, so a 4-digit COMP argument
      *>       reaches a 6-digit DISPLAY formal as 000042 (14.2.3 GR9's second regime allocates the record
      *>       with the FORMAL's description and COMPUTEs the argument into it).
      *>   A1  rule 2d - alphanumeric into alphanumeric: MOVE rules, left justified, space padded to 6.
      *>   I1  rule 2d - an unsigned INTEGER numeric argument into an alphanumeric formal is a conforming MOVE
      *>       (14.9.25.3 Table 16), delivered as its digit characters.
      *>   L1  rule 2d over a LITERAL argument, and V1 rule 2a over a BY VALUE numeric literal.
      *>   Y1  rule 2c - "If the formal parameter is described with the ANY LENGTH clause, its length is
      *>       considered to match the length of the corresponding argument", which is also the FIRST arm of
      *>       14.2.3 GR9's second regime: "a data item of the same category, usage, and length as the
      *>       argument, if the formal parameter is described with the ANY LENGTH clause". With N1/S above
      *>       (the "otherwise" arm - the formal's own description) and pb165_dynamic_length_boundary (the
      *>       DYNAMIC LENGTH arm), all THREE arms of that regime are pinned.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4) COMP VALUE 42.
       01 A PIC X(3) VALUE "AB".
       01 I PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB165AN" AS NESTED USING BY CONTENT N
           CALL "PB165AA" AS NESTED USING BY CONTENT A
           CALL "PB165AA" AS NESTED USING BY CONTENT I
           CALL "PB165AA" AS NESTED USING BY CONTENT "ZQ"
           CALL "PB165AV" AS NESTED USING BY VALUE 55
           CALL "PB165AY" AS NESTED USING BY CONTENT A
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165AN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(6).
       PROCEDURE DIVISION USING LN.
       M1.
           DISPLAY "N1=" LN
           GOBACK.
       END PROGRAM PB165AN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165AA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA PIC X(6).
       PROCEDURE DIVISION USING LA.
       M2.
           DISPLAY "S=[" LA "]"
           GOBACK.
       END PROGRAM PB165AA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165AV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LV PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE LV.
       M3.
           DISPLAY "V1=" LV
           GOBACK.
       END PROGRAM PB165AV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB165AY.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LY PIC X ANY LENGTH.
       PROCEDURE DIVISION USING LY.
       M4.
           DISPLAY "Y1=[" LY "] LEN=" FUNCTION LENGTH(LY)
           GOBACK.
       END PROGRAM PB165AY.
       END PROGRAM PB165A.
*>--- test
*> id: pb132-call-byref-object-data
*> rules: [SR-14.9.4.3-3]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR3 sentence 2: with BY REFERENCE specified or implied, identifier-2 shall not be
      *> defined in the working-storage or file section of a factory or an instance object. The predicate
      *> (DataBinder.OoIsObjectData) had exactly two consumers, both INVOKE (kb/Work PB132).
       IDENTIFICATION DIVISION.
       CLASS-ID. CPB132.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPB132.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ-W PIC 9(4).
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P.
           CALL "SUB" USING OBJ-W
           GOBACK.
       END METHOD M1.
       END OBJECT.
       END CLASS CPB132.
*>--- test
*> id: pb239-call-address-formal-category
*> rules: [SR-14.9.4.3-3]
*> portable: unverified
*>---
      *> kb/Work PB239 - an address-identifier argument meets its formal
      *> under ISO 14.8.2 (14.9.4.3 SR25 imports it into Format 2).
      *> 14.8.2.3.2: "If either the argument or the formal parameter is of
      *> class pointer, the corresponding formal parameter or argument shall
      *> be of class pointer and the corresponding items shall be of the same
      *> category." ADDRESS OF R is a data item of category data-pointer
      *> (8.4.3.11.4 GR1); the AS NESTED callee's formal is PIC X(5) - a
      *> non-conforming pairing the activating element can see at compile
      *> time (COBOL1688).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB239NCI" AS NESTED USING ADDRESS OF R
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB239NCI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 F PIC X(5).
       PROCEDURE DIVISION USING F.
       MAIN.
           DISPLAY F
           GOBACK.
       END PROGRAM PB239NCI.
       END PROGRAM PB239NC.
