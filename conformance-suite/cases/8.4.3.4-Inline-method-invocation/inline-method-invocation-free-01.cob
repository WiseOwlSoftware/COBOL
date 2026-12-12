*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1430-invocation-operator-spacing
*> rules: [FMT-8.4.3.4.2]
*> portable: unverified
*>---
      *> kb/Work PB1430 - ISO 8.7.4: "The invocation operator is the two
      *> contiguous COBOL characters '::', which shall be immediately
      *> preceded and followed by a separator space." A1:: "GETNAME" has
      *> no space before the operator and no literal beside it, so no
      *> 8.3.5 rule can see it; it used to compile and run. COBOL2993.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1430N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1430N2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB1430N2C.
       01 W  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1430N2C "NEW" RETURNING A1.
           MOVE A1:: "GETNAME" TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PB1430N2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1430N2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(7).
       PROCEDURE DIVISION RETURNING R.
       MAIN.
           MOVE "ACCOUNT" TO R.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB1430N2C.
*>--- test
*> id: pb1430_operator_separator_spaces
*> rules: [FMT-8.4.3.4.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1430 - the conforming side of two rules this compiler
      *> now enforces, so the enforcement can never reject legal source:
      *>  ISO 8.7.4 / 8.7.3: the invocation operator '::' and the
      *>   concatenation operator '&' "shall be immediately preceded and
      *>   followed by a separator space" - and 6.4.2 says "The last
      *>   nonblank character of each line is treated as if it were
      *>   followed by a space", so an operator at either end of a line
      *>   is conforming;
      *>  ISO 8.4.3.4.2: a written parenthesis pair holds one or more
      *>   arguments (the brace repeats inside the one pair), separated by
      *>   separator spaces or separator commas.
      *> Every expected value is DERIVED from the standard, not captured:
      *>   1, 2  8.4.3.4.4 GR1 b): the temporary is described like the
      *>         method's RETURNING item PIC X(7) "ACCOUNT"; MOVE to
      *>         PIC X(8) left-justifies and space-fills (14.9.25.4) ->
      *>         "ACCOUNT ".
      *>   3     GR1 a): (3 4) are the USING arguments, 3 + 4 = 7 -> 0007.
      *>   4     (5, 6), the separator comma form: 5 + 6 = 11 -> 0011.
      *>   5     8.8.3.3 GR2: the value is the concatenation of the
      *>         operands, "AB" & "C" & "D" -> "ABCD".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1430SP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1430SPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB1430SPC.
       01 W  PIC X(8).
       01 W4 PIC X(4).
       01 N  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1430SPC "NEW" RETURNING A1.
           MOVE A1
               :: "GETNAME" TO W.
           DISPLAY "1=" W.
           MOVE SPACES TO W.
           MOVE A1 ::
               "GETNAME" TO W.
           DISPLAY "2=" W.
           MOVE A1 :: "SUM2" (3 4) TO N.
           DISPLAY "3=" N.
           MOVE A1 :: "SUM2" (5, 6) TO N.
           DISPLAY "4=" N.
           MOVE "AB"
               & "C" &
               "D" TO W4.
           DISPLAY "5=" W4.
           GOBACK.
       END PROGRAM PB1430SP.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1430SPC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(7).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE "ACCOUNT" TO LK-NAME.
       END METHOD GETNAME.
       METHOD-ID. SUM2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-A   PIC 9(4).
       01 LK-B   PIC 9(4).
       01 LK-RES PIC 9(4).
       PROCEDURE DIVISION USING LK-A LK-B RETURNING LK-RES.
       MAIN.
           ADD LK-A LK-B GIVING LK-RES.
       END METHOD SUM2.
       END OBJECT.
       END CLASS PB1430SPC.
*>--- test
*> id: pb1425-inline-function-receiver-universal
*> rules: [GR-8.4.3.4.4-1]
*> portable: unverified
*>---
      *> kb/Work PB1425 - ISO 8.4.3.4.3 SR2: "Identifier-1 shall be of class object; neither the predefined
      *>   object reference NULL nor a universal object reference shall be specified." A function-identifier
      *>   is a legal identifier-1 of an inline method invocation (8.4.3.1.3 SR1), and SR2 asks the item it
      *>   references: PB1425N3F returns a UNIVERSAL object reference, so `FUNCTION PB1425N3F (1) :: "SPEAK"`
      *>   is refused by SR2 (COBOL2138) - an INVOKE statement is the form that takes a universal receiver.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1425N3F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425N3K.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-SEED PIC 9.
       01 L-OBJ USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING L-SEED RETURNING L-OBJ.
           INVOKE PB1425N3K "NEW" RETURNING L-OBJ
           GOBACK.
       END FUNCTION PB1425N3F.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425N3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425N3K
           FUNCTION PB1425N3F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6).
       PROCEDURE DIVISION.
           MOVE FUNCTION PB1425N3F (1) :: "NAME" TO W
           STOP RUN.
       END PROGRAM PB1425N3.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425N3K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. NAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC X(6).
       PROCEDURE DIVISION RETURNING LN.
           MOVE "K-NAME" TO LN.
       END METHOD NAME.
       END OBJECT.
       END CLASS PB1425N3K.
*>--- test
*> id: pb1425-invoke-receiver-not-object
*> rules: [GR-8.4.3.4.4-1]
*> portable: unverified
*>---
      *> kb/Work PB1425 - ISO 14.9.23.3 SR1: "Identifier-1 shall be an object reference." An inline method
      *>   invocation is a legal INVOKE receiver only when the temporary it references is one (8.4.3.4.4 GR1:
      *>   the method's RETURNING description). WHO returns PIC 9(4), so `INVOKE A1 :: "WHO" "SPEAK"` names
      *>   a numeric receiver and is refused by SR1 (COBOL0824), naming the receiver as written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425N1K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB1425N1K.
       PROCEDURE DIVISION.
           INVOKE PB1425N1K "NEW" RETURNING A1
           INVOKE A1 :: "WHO" "SPEAK"
           STOP RUN.
       END PROGRAM PB1425N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425N1K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LW PIC 9(4).
       PROCEDURE DIVISION RETURNING LW.
           MOVE 1 TO LW.
       END METHOD WHO.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPOKEN".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS PB1425N1K.
*>--- test
*> id: pb6378_receiver_subscript_function_once
*> rules: [GR-8.4.3.4.4-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB6378 - an inline method invocation resolves its identifier-1 ONCE.
      *> ISO/IEC 1989:2023 14.6.4: "item identification is done for an identifier as the first step in the
      *> evaluation of that identifier"; a function-bearing subscript of the receiver is part of that identifier,
      *> so the user-defined function it contains is activated once per execution of the invocation.
      *> Expected values are DERIVED: PB6378IX displays "IX" on each activation and returns 2, so
      *>   1   DISPLAY of OBJ OF T (PB6378IX) :: "GETNAME" activates the function once -> one "IX" line, then "1=SECOND ".
      *>   2   the same receiver in a MOVE -> one more "IX" line, then "2=SECOND ".
      *> Two activations per invocation would print two "IX" lines before each result.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB6378IX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-IX PIC 9(4).
       PROCEDURE DIVISION RETURNING L-IX.
           DISPLAY "IX"
           MOVE 2 TO L-IX
           GOBACK.
       END FUNCTION PB6378IX.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6378P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6378C
           FUNCTION PB6378IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 OBJ USAGE OBJECT REFERENCE PB6378C OCCURS 3.
       01 T TYPE TT.
       01 W  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB6378C "NEW" RETURNING OBJ OF T (1).
           INVOKE PB6378C "NEW" RETURNING OBJ OF T (2).
           INVOKE OBJ OF T (2) "SETNM" USING BY CONTENT "SECOND  ".
           DISPLAY "1=" OBJ OF T (FUNCTION PB6378IX) :: "GETNAME".
           MOVE OBJ OF T (FUNCTION PB6378IX) :: "GETNAME" TO W.
           DISPLAY "2=" W.
           GOBACK.
       END PROGRAM PB6378P.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB6378C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM PIC X(8).
       PROCEDURE DIVISION.
       METHOD-ID. SETNM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NM PIC X(8).
       PROCEDURE DIVISION USING LK-NM.
       MAIN.
           MOVE LK-NM TO NM.
       END METHOD SETNM.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(8).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE NM TO LK-NAME.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB6378C.
*>--- test
*> id: pb1425_computed_object_reference_operands
*> rules: [GR-8.4.3.4.4-1, FMT-14.9.29.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1425 (with PB1197) - an object-reference position takes every identifier format that
      *> can yield an object reference.
      *>
      *> THE RULES. ISO/IEC 1989:2023 14.9.23.3 SR1: "Identifier-1 shall be an object reference." 14.9.29.3
      *> SR2: "Identifier-1 shall be an object reference; the predefined object references NULL and SUPER
      *> shall not be specified." 8.4.3.1.3 SR1 makes an identifier "any of the formats for an identifier", so
      *> an inline method invocation (8.4.3.1.2 Format 4) and a function-identifier (Format 1) are legal there
      *> whenever the item they reference is an object reference: 8.4.3.4.4 GR1 - "An inline method
      *> invocation references a temporary data item with the same class, category, and content as the
      *> temp-identifier", whose description is the method's RETURNING item (GR1 b); 8.4.3.2.1 - a
      *> function-identifier references "the unique data item that results from the evaluation of a function".
      *> A function-identifier is also a legal identifier-1 of an inline invocation (8.4.3.1.3 SR1).
      *>
      *> THE CLASS. PB1425K holds a number NM. SETNM stores it, WHO returns it, ME returns SELF (typed
      *> PB1425K), SPEAK displays SPOKEN-<NM>. The function PB1425MK (n) makes a new PB1425K whose NM is n.
      *>
      *> EXPECTED OUTPUT
      *>   0007          INVOKE A1 :: "ME" "WHO" RETURNING W - the receiver is the temporary ME returns: A1.
      *>   0001          INVOKE FUNCTION PB1425MK (1) "WHO" RETURNING W - the function's new object.
      *>   SPOKEN-0002   INVOKE PB1425MK (2) "SPEAK" - the FUNCTION keyword omitted (8.4.3.2.3 SR2).
      *>   SPOKEN-0007   INVOKE A1 :: "ME" :: " ME " "SPEAK" - a chained segment; the spaces around ME are not
      *>                 part of the method name (the externalized-name formation, DOC-A.1-68).
      *>   0003          MOVE FUNCTION PB1425MK (3) :: "WHO" TO W - a function-identifier as identifier-1.
      *>   CAUGHT-0007   RAISE A1 :: "ME" - the raised object is A1's; the declarative for class PB1425K runs
      *>   AFTER-1       and execution continues after the RAISE (14.9.29.4).
      *>   CAUGHT-0004   RAISE FUNCTION PB1425MK (4)
      *>   AFTER-2
      *>   0005          INVOKE FUNCTION PB1425UF (5) "WHO" RETURNING W - PB1425UF returns a UNIVERSAL object
      *>                 reference, so the INVOKE takes the dynamic path (14.9.23.4 GR7 c)).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1425MK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425K.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-SEED PIC 9(4).
       01 L-OBJ USAGE OBJECT REFERENCE PB1425K.
       PROCEDURE DIVISION USING L-SEED RETURNING L-OBJ.
           INVOKE PB1425K "NEW" RETURNING L-OBJ
           INVOKE L-OBJ "SETNM" USING BY CONTENT L-SEED
           GOBACK.
       END FUNCTION PB1425MK.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1425UF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425K.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 S-SEED PIC 9(4).
       LINKAGE SECTION.
       01 L-SEED PIC 9(4).
       01 L-ANY USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING L-SEED RETURNING L-ANY.
           MOVE L-SEED TO S-SEED
           INVOKE PB1425K "NEW" RETURNING L-ANY
           INVOKE L-ANY "SETNM" USING S-SEED
           GOBACK.
       END FUNCTION PB1425UF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425K
           FUNCTION PB1425MK
           FUNCTION PB1425UF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB1425K.
       01 U  USAGE OBJECT REFERENCE.
       01 W  PIC 9(4).
       01 SEVEN PIC 9(4) VALUE 7.
       01 RAISES PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       K-SEC SECTION.
           USE AFTER EXCEPTION OBJECT PB1425K.
       K-P.
           SET U TO EXCEPTION-OBJECT
           INVOKE U "WHO" RETURNING W
           DISPLAY "CAUGHT-" W.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE PB1425K "NEW" RETURNING A1
           INVOKE A1 "SETNM" USING SEVEN
           INVOKE A1 :: "ME" "WHO" RETURNING W
           DISPLAY W
           INVOKE FUNCTION PB1425MK (1) "WHO" RETURNING W
           DISPLAY W
           INVOKE PB1425MK (2) "SPEAK"
           INVOKE A1 :: "ME" :: " ME " "SPEAK"
           MOVE FUNCTION PB1425MK (3) :: "WHO" TO W
           DISPLAY W
           RAISE A1 :: "ME"
           ADD 1 TO RAISES
           DISPLAY "AFTER-" RAISES
           RAISE FUNCTION PB1425MK (4)
           ADD 1 TO RAISES
           DISPLAY "AFTER-" RAISES
           INVOKE FUNCTION PB1425UF (5) "WHO" RETURNING W
           DISPLAY W
           GOBACK.
       END PROGRAM PB1425P.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. SETNM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(4).
       PROCEDURE DIVISION USING LN.
           MOVE LN TO NM.
       END METHOD SETNM.
       METHOD-ID. WHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LW PIC 9(4).
       PROCEDURE DIVISION RETURNING LW.
           MOVE NM TO LW.
       END METHOD WHO.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-ME USAGE OBJECT REFERENCE PB1425K.
       PROCEDURE DIVISION RETURNING LK-ME.
           SET LK-ME TO SELF.
       END METHOD ME.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPOKEN-" NM.
       END METHOD SPEAK.
       END OBJECT.
       END CLASS PB1425K.
*>--- test
*> id: pb892_inline_invocation_resume
*> rules: [GR-8.4.3.4.4-2, GR-14.9.18.4-1, GR-14.9.33.4-2]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB892 - the INLINE-INVOCATION and OBJECT-PROPERTY arms of
      *> the operand-activation rule, and the EC-FUNCTION-NOT-FOUND arm of
      *> a per-evaluation function reference. ISO 14.9.33.4 GR2 a) 2.:
      *> "for an inline invocation or a function invocation, it is the
      *> statement in which the inline invocation or function invocation
      *> was specified" that RESUME AT NEXT STATEMENT resumes after;
      *> 14.9.18.4 GR1 b) raises a propagated condition in the activating
      *> element. 8.4.3.9.4 GR1 gets a property value "as though the
      *> associated get property method were invoked, in accordance with
      *> the rules of the INVOKE statement" - written as an operand, so it
      *> takes the operand-activation landing (PB892's determination).
      *>
      *> C1 COMPUTE X = S :: "WORK" + 1 (hoisted): X stays 5.
      *> C2 PERFORM UNTIL S :: "WORK" = 7 (per evaluation): after it.
      *> C3 INVOKE S "WORK" RETURNING X - an INVOKE STATEMENT is its own
      *>    applicable statement, and the result is returned before the
      *>    raise (GR1 b)), so X = 7.
      *> C4 COMPUTE X = P OF S + 1 (the GET accessor): X stays 7.
      *> C5 PERFORM UNTIL FUNCTION PB892MISS = 7 - no definition is
      *>    locatable, EC-FUNCTION-NOT-FOUND (8.4.3.2.4 GR6) is enabled
      *>    and its declarative resumes after the PERFORM.
      *> ISO 10.6.2 SR1: the function prototype precedes every other
      *> source unit of the compilation group.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB892MISS IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
       END FUNCTION PB892MISS.
       >>TURN EC-USER-PB2 EC-FUNCTION-NOT-FOUND CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB892I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB892K
           FUNCTION PB892MISS
           PROPERTY P.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S USAGE OBJECT REFERENCE PB892K.
       01 X PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HU SECTION. USE AFTER EXCEPTION CONDITION EC-USER-PB2.
       HU-P.
           DISPLAY "DECL-U".
           RESUME AT NEXT STATEMENT.
       HF SECTION. USE AFTER EXCEPTION CONDITION EC-FUNCTION-NOT-FOUND.
       HF-P.
           DISPLAY "DECL-NF".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE PB892K "NEW" RETURNING S.
           COMPUTE X = S :: "WORK" + 1.
           DISPLAY "X1=" X.
           PERFORM UNTIL S :: "WORK" = 7
               DISPLAY "BODY-2"
           END-PERFORM.
           DISPLAY "AFTER-2".
           INVOKE S "WORK" RETURNING X.
           DISPLAY "X3=" X.
           COMPUTE X = P OF S + 1.
           DISPLAY "X4=" X.
           PERFORM UNTIL FUNCTION PB892MISS = 7
               DISPLAY "BODY-5"
           END-PERFORM.
           DISPLAY "AFTER-5".
           STOP RUN.
       END PROGRAM PB892I.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB892K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 99.
       PROCEDURE DIVISION RETURNING LK-R RAISING EC-USER-PB2.
       W-P.
           MOVE 7 TO LK-R.
           GOBACK RAISING EXCEPTION EC-USER-PB2.
       END METHOD WORK.
       METHOD-ID. GET PROPERTY P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-P PIC 99.
       PROCEDURE DIVISION RETURNING LK-P RAISING EC-USER-PB2.
       P-P.
           MOVE 40 TO LK-P.
           GOBACK RAISING EXCEPTION EC-USER-PB2.
       END METHOD.
       END OBJECT.
       END CLASS PB892K.
*>--- test
*> id: pb1142-divide-into-inline-receiver
*> rules: [SR-8.4.3.4.3-1, FMT-14.9.26.2]
*> portable: unverified
*>---
      *> kb/Work PB1142 - ISO 8.4.3.4.3 SR1: "Inline method invocation shall not be specified as a
      *> receiving operand." DIVIDE Format 1 (14.9.12.2) prints INTO {identifier-2 [rounded-phrase]}, a
      *> RECEIVER, so an inline invocation there is illegal (COBOL1689). The per-verb Format-1 screen
      *> enumerated literal and function-identifier only; the invocation fell through with no receiver
      *> and the emitter CRASHED (InvalidOperationException: Sequence contains no elements). The same
      *> statement with GIVING is Format 2 and legal (2002/pb1142_arithmetic_identifier_operands).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1142N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1142N1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3)V9 VALUE 2.5.
       01 OB USAGE OBJECT REFERENCE PB1142N1C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1142N1C "NEW" RETURNING OB.
           DIVIDE A INTO OB :: "GETX".
           STOP RUN.
       END PROGRAM PB1142N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1142N1C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC 9(3)V9.
       PROCEDURE DIVISION RETURNING LK-X.
       MAIN.
           MOVE 4 TO LK-X.
       END METHOD GETX.
       END OBJECT.
       END CLASS PB1142N1C.
*>--- test
*> id: pb1429-inline-chained-universal
*> rules: [SR-8.4.3.4.3-2]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.4.3 SR2: "Identifier-1 shall be of class object; neither
      *> the predefined object reference NULL nor a universal object reference
      *> shall be specified."  Identifier is defined recursively (§2023:8.4.3.1.3
      *> SR1), so in `A1 :: "UNIV" :: "GETNAME"` the inline invocation
      *> `A1 :: "UNIV"` IS identifier-1 of the second invocation, and UNIV
      *> returns a UNIVERSAL object reference (§2023:8.4.3.4.4 GR1b: the temporary
      *> has the description of the RETURNING item).  SR2 refuses that receiver
      *> with the same named diagnostic, COBOL2138, that a written universal
      *> identifier-1 draws.  kb/Work PB1429: the chained segment's receiver was
      *> never screened and the compile ended in the COBOL2362 internal error.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1429N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1429C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB1429C.
       01 W  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1429C "NEW" RETURNING A1.
           MOVE A1 :: "UNIV" :: "GETNAME" TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PB1429N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1429C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. UNIV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING LK-U.
       MAIN.
           SET LK-U TO SELF.
       END METHOD UNIV.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(8).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE "ACCOUNT" TO LK-NAME.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB1429C.
*>--- test
*> id: pb428-inline-invocation-null-receiver
*> rules: [SR-8.4.3.4.3-2, SR-14.9.25.3-3]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.4.3 SR2: "Identifier-1 shall be of class object; neither
      *> the predefined object reference NULL nor a universal object reference
      *> shall be specified."  BOTH excluded receivers are written here, and
      *> both are syntactically REACHABLE on purpose: the inline form reuses
      *> INVOKE's own `objectReference` receiver rule so that §2023:8.4.3.4.4 GR1's
      *> equivalence cannot be broken by the two forms disagreeing about what
      *> a receiver is (the superset parse).  SR2 is therefore enforced by a
      *> NAMED bind-time diagnostic, COBOL2138, never by the construct's
      *> absence from the grammar.  kb/Work PB428.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB428N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB428N2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 UNI USAGE OBJECT REFERENCE.
       01 W   PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE NULL :: "GETNAME" TO W.
           MOVE UNI :: "GETNAME" TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PB428N2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB428N2C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(8).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE "ACCOUNT" TO LK-NAME.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS PB428N2C.
*>--- test
*> id: pb1051_method_by_value
*> rules: [SR-8.4.3.4.3-3, GR-9.3.6-L3.5, GR-9.3.8.2.3-1, SR-11.8.3-2, GR-13.7.4-4, SR-14.2.2-2, GR-14.2.3-4, SR-14.9.23.3-5, SR-14.9.23.3-14, SR-14.9.23.3-15, SR-14.9.23.3-16, SR-14.9.23.3-21, GR-14.9.23.4-4, GR-14.9.23.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1051 -- a METHOD formal declared BY VALUE (numeric, pointer and object-reference formals).
      *> ISO 14.2.2 SR2 (cite.py --check 14.2.2 "Each data-name-1 specified in a BY VALUE phrase shall be
      *> defined as a data item of class numeric, message-tag, object, or pointer" -> OK 14.2.2 2)).
      *> 14.9.23.3 SR5 b) (cite.py --check 14.9.23.3 "If a BY VALUE phrase is specified for an argument, a BY
      *> VALUE phrase shall be specified or implied for the corresponding formal parameter" -> OK 14.9.23.3 5) b))
      *> and 14.9.23.4 GR6 b) (cite.py --check 14.9.23.4 "When the BY VALUE phrase is specified or implied for the
      *> corresponding formal parameter, BY VALUE is assumed" -> OK 14.9.23.4 6) b)): a bare argument into a BY
      *> VALUE formal is BY VALUE. 14.2.3 GR10: the formal is a detached copy; the callee's store never reaches the
      *> caller. 14.2.3 GR4 (cite.py --check 14.2.3 "Both the BY REFERENCE and the BY VALUE phrases are
      *> transitive" -> OK 14.2.3 4)): the second formal of USING BY VALUE A B is BY VALUE too.
      *> 9.3.8.2.3 rule 1: the class implements the interface prototype with the identical BY VALUE formal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBV
           INTERFACE IBV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBV.
       01 N PIC S9(4) COMP-5 VALUE 42.
       01 M PIC S9(4) COMP-5 VALUE 5.
       01 K PIC S9(4) COMP-5 VALUE 0.
       01 E PIC -(4)9.
       01 PTR USAGE POINTER.
       01 OTH USAGE OBJECT REFERENCE CBV.
       01 IB USAGE OBJECT REFERENCE IBV.
       01 TOT PIC S9(6) COMP-5.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBV "NEW" RETURNING O.
           INVOKE CBV "NEW" RETURNING OTH.
      *> numeric, written BY VALUE: the callee adds 1 to its copy
           INVOKE O "M" USING BY VALUE N.
           MOVE N TO E.
           DISPLAY "N=" E.
      *> the same with no phrase: the formal is BY VALUE, so the argument is (GR6 b))
           INVOKE O "M" USING N.
           MOVE N TO E.
           DISPLAY "N=" E.
      *> a literal, and the transitive second formal
           INVOKE O "ADD2" USING BY VALUE 1 2 RETURNING TOT.
           MOVE TOT TO E.
           DISPLAY "TOT=" E.
           INVOKE O "ADD2" USING N M RETURNING TOT.
           MOVE TOT TO E.
           DISPLAY "TOT=" E.
      *> pointer: the callee SETs its copy to NULL; the caller's pointer is untouched
           SET PTR TO ADDRESS OF N.
           INVOKE O "SETPTR" USING BY VALUE PTR.
           IF PTR = NULL
              DISPLAY "PTR NULL"
           ELSE
              DISPLAY "PTR KEPT"
           END-IF.
      *> object reference: the callee SETs its copy to NULL; the caller's reference is untouched
           INVOKE O "SETOBJ" USING BY VALUE OTH.
           IF OTH = NULL
              DISPLAY "OTH NULL"
           ELSE
              DISPLAY "OTH KEPT"
           END-IF.
      *> BY VALUE is transitive until BY REFERENCE (14.2.3 GR4): A is BY VALUE, B and C are BY REFERENCE, so
      *> the bare arguments for B and C are written back and the one for A is not
           MOVE 10 TO N.
           MOVE 20 TO M.
           MOVE 30 TO K.
           INVOKE O "MIX" USING N M K.
           MOVE N TO E.
           DISPLAY "MIX N=" E.
           MOVE M TO E.
           DISPLAY "MIX M=" E.
           MOVE K TO E.
           DISPLAY "MIX K=" E.
      *> an interface prototype with a BY VALUE formal, implemented identically
           SET IB TO O.
           MOVE 6 TO N.
           INVOKE IB "TWICE" USING BY VALUE N RETURNING TOT.
           MOVE TOT TO E.
           DISPLAY "TWICE=" E.
      *> the INLINE form (8.4.3.4.3): no BY phrase, so the BY VALUE formal makes the argument BY VALUE (GR6 b))
           MOVE O :: "TWICE" (N) TO TOT.
           MOVE TOT TO E.
           DISPLAY "INLINE=" E.
           GOBACK.
       END PROGRAM PB1051D.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBV.
       PROCEDURE DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP-5.
       01 R PIC S9(6) COMP-5.
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
       END METHOD TWICE.
       END INTERFACE IBV.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IBV.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IBV.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC -(4)9.
       LINKAGE SECTION.
       01 LN PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING BY VALUE LN.
           MOVE LN TO E.
           DISPLAY "LN=" E.
           ADD 1 TO LN.
       END METHOD M.
       METHOD-ID. ADD2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP-5.
       01 B PIC S9(4) COMP-5.
       01 R PIC S9(6) COMP-5.
       PROCEDURE DIVISION USING BY VALUE A B RETURNING R.
           COMPUTE R = A + B.
           MOVE 0 TO A.
       END METHOD ADD2.
       METHOD-ID. MIX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP-5.
       01 B PIC S9(4) COMP-5.
       01 C PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING BY VALUE A BY REFERENCE B C.
           ADD 1 TO A.
           ADD 1 TO B.
           ADD 1 TO C.
       END METHOD MIX.
       METHOD-ID. SETPTR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION USING BY VALUE LP.
           SET LP TO NULL.
       END METHOD SETPTR.
       METHOD-ID. SETOBJ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LO USAGE OBJECT REFERENCE CBV.
       PROCEDURE DIVISION USING BY VALUE LO.
           SET LO TO NULL.
       END METHOD SETOBJ.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP-5.
       01 R PIC S9(6) COMP-5.
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
           COMPUTE R = A * 2.
       END METHOD TWICE.
       END OBJECT.
       END CLASS CBV.
*>--- test
*> id: pb1051-by-value-argument-alphanumeric
*> rules: [SR-8.4.3.4.3-3, SR-14.9.23.3-15]
*> portable: unverified
*>---
      *> kb/Work PB1051 -- ISO 14.9.23.3 SR15 (cite.py --check 14.9.23.3 "If identifier-5 or its
      *> corresponding formal parameter is specified with the BY VALUE phrase, identifier-5 shall be of
      *> class message-tag, numeric, object or pointer" -> OK 14.9.23.3 15)): X is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBVN1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBVN1.
       01 N PIC S9(4) COMP-5 VALUE 42.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBVN1 "NEW" RETURNING O.
           INVOKE O "M" USING BY VALUE X.
           STOP RUN.
       END PROGRAM PB1051N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING BY VALUE LN.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBVN1.
