*>--- conformance-file
*> source-format: free
*>---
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
*>--- test
*> id: pb128-call-constant-by-reference
*> rules: [SR-14.9.4.3-5]
*> portable: unverified
*>---
      *> ISO 13.18.15.3 SR2: no part of a CONSTANT RECORD may be a receiving operand. CALL BY REFERENCE
      *> arguments bypassed the receiving chokepoint via a direct resolve, so the callee could silently
      *> overwrite a structured constant (kb/Work PB128; batch 8's SR-14.9.4.3-5 find).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB128NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K CONSTANT RECORD.
          05 KA PIC X(4) VALUE "AAAA".
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING BY REFERENCE KA
           STOP RUN.
*>--- test
*> id: pb258_call_address_identifier_sending
*> rules: [SR-14.9.4.3-5]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB258 - inventory row SR-14.9.4.3-5, the exception arm.
      *> ISO 14.9.4.3 SR5: "If the BY REFERENCE phrase is specified or
      *> implied for an identifier-2 and identifier-2 is not an
      *> address-identifier, it is a receiving operand." SR4: "... or if
      *> identifier-2 is an address-identifier, identifier-2 is a sending
      *> operand." The exception is load-bearing: 8.4.3.11.3 SR5 and
      *> 8.4.3.13.3 SR4 say of each address-identifier "This identifier
      *> format shall not be specified as a receiving operand", and Annex
      *> D.6.5.6.4: "it will never be updated even when passed by
      *> reference. It behaves like being passed by content."
      *>
      *> THE DISCRIMINATING CASE: in ONE statement, an address-identifier
      *> and an ordinary identifier-2, both BY REFERENCE (specified, then
      *> implied). Each callee stores into BOTH formals. The ordinary
      *> identifier-2 is receiving (14.2.3 GR8: the formal "occupies the
      *> same storage area as the argument"), so its store reaches the
      *> caller; the address-identifier is sending, so its store does not.
      *> In Format 2 the ordinary identifier-2 is itself a POINTER (SR10,
      *> the class-pointer ban, is a FORMAT 1 rule), so the two arguments
      *> share their class and differ ONLY in being an address-identifier.
      *>
      *> EXPECTED VALUES, DERIVED FROM THE RULES:
      *>  1. Format 1, BY REFERENCE ADDRESS OF R N. 8.4.3.11.4 GR1: the
      *>     pointer "contains the address of identifier-1", so LR=HEL and
      *>     the MOVE through it lands in R: R=XYZLO. The callee's ADD 5
      *>     reaches N (receiving): N=0015.
      *>  2. Format 1 again, bare: 14.9.4.4 GR5 assumes BY REFERENCE. The
      *>     first call's SET LA TO NULL did not reach anything (sending),
      *>     so the address is live: LR=XYZ; N receives again: N=0020.
      *>  3. Format 2 data arm, BY REFERENCE ADDRESS OF R, BY REFERENCE P
      *>     with P set to ADDRESS OF R: PA>XYZLO, PP>XYZLO. The callee
      *>     nulls both formals; P received the store: P=NULL.
      *>  4. Format 2 bare (14.9.4.4 GR9 a)1: an argument meeting SR3 is
      *>     BY REFERENCE), P NOT reset: PA>XYZLO (the address-identifier
      *>     is fresh) while PP=NULL (the store of call 3 persisted).
      *>  5. Format 2 program arm, the same shape over PROGRAM-POINTERs:
      *>     the address of PB258TG and Q set to it. Call 5: both
      *>     activate it (TARGET CALLED twice), the callee nulls both
      *>     formals, Q=NULL. Call 6, bare, Q not reset: the
      *>     address-identifier activates PB258TG (TARGET CALLED) and
      *>     QP=NULL.
      *> Below 2002 every address-identifier operand is refused by the
      *> edition gate: conformance:cases/14.9.4-CALL/pb239-call-address-identifier-at-85.
      *> 12.3.8.4 GR10 a)/b): each Format-2 callee is given a program
      *> prototype definition ahead of every other unit (10.6.2 SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258PR IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PA USAGE POINTER.
       01 PP USAGE POINTER.
       PROCEDURE DIVISION USING BY REFERENCE PA PP.
       END PROGRAM PB258PR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258PQ IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 QA USAGE PROGRAM-POINTER.
       01 QP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING BY REFERENCE QA QP.
       END PROGRAM PB258PQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB258PR
           PROGRAM PB258PQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(5) VALUE "HELLO".
       01 N PIC 9(4) VALUE 10.
       01 P USAGE POINTER.
       01 Q USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB258F1" USING BY REFERENCE ADDRESS OF R N
           DISPLAY "R=" R " N=" N
           CALL "PB258F1" USING ADDRESS OF R N
           DISPLAY "R=" R " N=" N
           SET P TO ADDRESS OF R
           CALL PB258PR USING BY REFERENCE ADDRESS OF R
                              BY REFERENCE P
           IF P = NULL DISPLAY "P=NULL" ELSE DISPLAY "P=SET" END-IF
           CALL PB258PR USING ADDRESS OF R P
           SET Q TO ADDRESS OF PROGRAM "PB258TG"
           CALL PB258PQ USING BY REFERENCE
                              ADDRESS OF PROGRAM "PB258TG"
                              BY REFERENCE Q
           IF Q = NULL DISPLAY "Q=NULL" ELSE DISPLAY "Q=SET" END-IF
           CALL PB258PQ USING ADDRESS OF PROGRAM "PB258TG" Q
           STOP RUN.
       END PROGRAM PB258MN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258F1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA USAGE POINTER.
       01 LN PIC 9(4).
       01 LR PIC X(3) BASED.
       PROCEDURE DIVISION USING LA LN.
       MAIN.
           IF LA = NULL
               DISPLAY "LA=NULL"
           ELSE
               SET ADDRESS OF LR TO LA
               DISPLAY "LR=" LR
               MOVE "XYZ" TO LR
           END-IF
           SET LA TO NULL
           ADD 5 TO LN
           GOBACK.
       END PROGRAM PB258F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258PR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PA USAGE POINTER.
       01 PP USAGE POINTER.
       01 LR PIC X(5) BASED.
       PROCEDURE DIVISION USING BY REFERENCE PA PP.
       MAIN.
           IF PA = NULL
               DISPLAY "PA=NULL"
           ELSE
               SET ADDRESS OF LR TO PA
               DISPLAY "PA>" LR
           END-IF
           IF PP = NULL
               DISPLAY "PP=NULL"
           ELSE
               SET ADDRESS OF LR TO PP
               DISPLAY "PP>" LR
           END-IF
           SET PA TO NULL
           SET PP TO NULL
           GOBACK.
       END PROGRAM PB258PR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258PQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 QA USAGE PROGRAM-POINTER.
       01 QP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING BY REFERENCE QA QP.
       MAIN.
           IF QA = NULL
               DISPLAY "QA=NULL"
           ELSE
               CALL QA
           END-IF
           IF QP = NULL
               DISPLAY "QP=NULL"
           ELSE
               CALL QP
           END-IF
           SET QA TO NULL
           SET QP TO NULL
           GOBACK.
       END PROGRAM PB258PQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB258TG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "TARGET CALLED"
           GOBACK.
       END PROGRAM PB258TG.
*>--- test
*> id: call_by_reference_wide_comp5
*> rules: [SR-14.9.4.3-5, GR-14.9.4.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work R12 - a native fixed-point leaf crosses the CALL boundary in a cell of its OWN carrier
      *> type, so a BinaryCapacity item's full container range survives BY REFERENCE aliasing.
      *> Derived from ISO/IEC 1989:2023:
      *>   14.2.3 GR8 - "the activated runtime element operates as if the formal parameter occupies the
      *>                same storage area as the argument": the callee's ADD is visible to the caller, and
      *>                a container-range value (CONFORMANCE.md DOC-A.1-208, the R10 ownership decision) must cross
      *>                whole. Before R12 the wide/unsigned tiers rode a half-implemented string crossing:
      *>                the generated C# did not compile for BY REFERENCE, and BY CONTENT truncated to the
      *>                picture-digit image.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R12MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W18 PIC 9(18) COMP-5.
       01 W19 PIC 9(19) COMP-5.
       01 BIG PIC 9(20).
       PROCEDURE DIVISION.
      *> The 8-byte unsigned container max (2^64-1) survives the round trip untouched.
           MOVE FUNCTION HIGHEST-ALGEBRAIC(W18) TO W18.
           CALL "R12ECHO" USING W18.
           MOVE W18 TO BIG.
           DISPLAY "W18-AFTER=" BIG.
      *> The 16-byte tier: the callee's ADD 1 reaches the caller's storage (GR8 aliasing).
           MOVE 5 TO W19.
           CALL "R12ADD1" USING W19.
           DISPLAY "W19-AFTER=" W19.
           GOBACK.
       END PROGRAM R12MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R12ECHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L18 PIC 9(18) COMP-5.
       PROCEDURE DIVISION USING L18.
           GOBACK.
       END PROGRAM R12ECHO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R12ADD1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L19 PIC 9(19) COMP-5.
       PROCEDURE DIVISION USING L19.
           ADD 1 TO L19.
           GOBACK.
       END PROGRAM R12ADD1.
*>--- test
*> id: pb132-call-bit-unaligned
*> rules: [SR-14.9.4.3-6]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR6: a BY REFERENCE bit item shall be described such that it is aligned on a byte
      *> boundary. B follows a same-level 3-bit item (8.5.1.6.3 rule 1 - it SHARES the byte), so it starts
      *> at bit 3 (kb/Work PB132; the 8.5.1.6.3 cursor walk is the one law - BitLayout.StartBitWithin).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 A PIC 1(3) USAGE BIT.
          02 B PIC 1(5) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING B
           STOP RUN.
*>--- test
*> id: pb132-call-bit-variable-subscript
*> rules: [SR-14.9.4.3-6]
*> portable: unverified
*>---
      *> ISO 14.9.4.3 SR6 (second clause): a BY REFERENCE bit item's subscripts shall consist of only
      *> fixed-point numeric literals or all-literal arithmetic expressions without exponentiation - a
      *> variable subscript leaves the referenced address unprovable at compile time.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          02 BT PIC 1(8) USAGE BIT OCCURS 3.
       01 I PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           CALL "SUB" USING BT(I)
           STOP RUN.
*>--- test
*> id: pb132_bit_byref_aligned
*> rules: [SR-14.9.4.3-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB132 - ISO 14.9.4.3 SR6's LEGAL side: a byte-aligned bit item (B8 starts the record;
      *> BT's 8-bit stride keeps every occurrence aligned, so the constant-subscripted BT(2) is provable
      *> at bit 8) passes BY REFERENCE, and 14.2.3 GR8 makes the callee's store visible to the caller.
      *> Derived: the callee moves B"01011110" through the reference formal into each argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132BA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 B8 PIC 1(8) USAGE BIT.
       01 T.
          02 BT PIC 1(8) USAGE BIT OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           MOVE B"10100001" TO B8
           MOVE B"11111111" TO BT(2)
           CALL "PB132BS" AS NESTED USING B8
           CALL "PB132BS" AS NESTED USING BT(2)
           DISPLAY "B8=" B8
           DISPLAY "BT2=" BT(2)
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132BS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING LB.
       P.
           MOVE B"01011110" TO LB
           GOBACK.
       END PROGRAM PB132BS.
       END PROGRAM PB132BA.
