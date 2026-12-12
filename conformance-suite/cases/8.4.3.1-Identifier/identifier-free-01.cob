*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1407_address_of_reference_modified
*> rules: [SR-8.4.3.1.3-1, SR-8.4.3.1.3-4, SR-8.4.3.1.3-10, GR-8.4.3.1.4-1, SR-8.4.3.11.3-4, FMT-8.4.3.11.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1407 -- ADDRESS OF a reference-modified identifier-1.
      *> ISO 8.4.3.11.3 SR4 a) itself speaks of "subscripting and
      *> reference modification in identifier-1", and identifier-1 is a
      *> general identifier (8.4.3.1.2), so a reference-modified operand
      *> is legal source.  8.4.3.11.4 GR1: the data-address-identifier
      *> "contains the address of identifier-1"; 8.4.3.3.4 GR5:
      *> reference modification "creates a unique data item that is a
      *> subset of the data item referenced by identifier-1", so that
      *> address is the one of its leftmost position.  Each address is
      *> re-based onto a BASED view (14.9.39 Format 7) and read back, so
      *> the DISPLAY proves where the pointer landed.  Legs: literal and
      *> data-name leftmost position, omitted length, a group, a
      *> qualified name, a NATIONAL item (positions are national
      *> characters, 13.18.60.4 GR8; two bytes each in this
      *> implementation, design D-N1), a subscripted element, a USAGE BIT
      *> item (positions are bit positions, 8.4.3.3.4 GR5 a)) and the
      *> pointer relation condition (8.8.4.2.16).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1407RM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(8) VALUE "ABCDEFGH".
       01 N PIC 9 VALUE 4.
       01 G.
          05 G1 PIC X(4) VALUE "WXYZ".
          05 G2 PIC X(4) VALUE "1234".
       01 NT PIC N(4) USAGE NATIONAL VALUE N"ABCD".
       01 TB.
          05 TE PIC X(3) OCCURS 3.
       01 BV PIC 1(16) USAGE BIT VALUE B"0100000101000010".
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 V3 PIC X(3) BASED.
       01 VN PIC N(2) USAGE NATIONAL BASED.
       01 V1 PIC X BASED.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO ADDRESS OF W(3:2)
           SET ADDRESS OF V3 TO P
           DISPLAY "LIT=" V3
           SET ADDRESS OF V3 TO ADDRESS OF W(N:2)
           DISPLAY "VAR=" V3
           SET ADDRESS OF V3 TO ADDRESS OF W(5:)
           DISPLAY "OMIT=" V3
           SET ADDRESS OF V3 TO ADDRESS OF G(3:4)
           DISPLAY "GRP=" V3
           SET ADDRESS OF V3 TO ADDRESS OF G2 OF G(2:2)
           DISPLAY "QUAL=" V3
           SET ADDRESS OF VN TO ADDRESS OF NT(3:2)
           DISPLAY "NAT=" VN
           MOVE "AAA" TO TE(1)
           MOVE "BBB" TO TE(2)
           MOVE "CCC" TO TE(3)
           SET ADDRESS OF V3 TO ADDRESS OF TE(2)(2:2)
           DISPLAY "TAB=" V3
           SET ADDRESS OF V1 TO ADDRESS OF BV(9:8)
           DISPLAY "BIT=" V1
           SET Q TO ADDRESS OF W(3:1)
           IF P = Q
               DISPLAY "EQ"
           END-IF
           IF ADDRESS OF W(3:2) = ADDRESS OF W
               DISPLAY "SAME-AS-W"
           ELSE
               DISPLAY "DIFF-FROM-W"
           END-IF
           GOBACK.
END PROGRAM PB1407RM.
*>--- test
*> id: pb428_inline_method_invocation
*> rules: [SR-8.4.3.1.3-1, SR-8.4.3.1.3-5, GR-8.4.3.1.4-1, SR-8.4.3.4.3-2, GR-8.4.3.4.4-1, SR-14.9.25.3-3, FMT-8.4.3.4.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:8.4.3.4 — INLINE METHOD INVOCATION, the §2023:8.4.3.1.2 Format 4 identifier.
      *> General format (§2023:8.4.3.4.2, rendered from the canonical PDF page 163 / printed folio 133):
      *>     { object-class-name-1 | identifier-1 } :: literal-1
      *>         [ ( { arithmetic-expression-1 | boolean-expression-1 | identifier-2 | literal-2
      *>               | OMITTED } … ) ]
      *> §2023:8.7.4 makes '::' the invocation operator; §2023:8.4.3.4.4 GR1 defines the construct as the equivalent
      *> INVOKE statement delivering into a temporary whose description is the invoked method's RETURNING
      *> item (GR1 b)). kb/Work PB428: before this, the construct was a raw parse error in EVERY position.
      *> Every expected value below is DERIVED from the standard, not captured:
      *>   1 MOVE …            §2023:14.9.25.4 GR5 / Table 16 alphanumeric→alphanumeric: left-justified, space
      *>                       filled, so the PIC X(7) "ACCOUNT" arrives in PIC X(8) as "ACCOUNT ".
      *>   2 argument          §2023:8.4.3.4.4 GR1a: the parenthesised operands are the USING arguments, so
      *>                       BAL 0 + 10 = 10, moved to PIC 9(4) → 0010.
      *>   3 arithmetic        §2023:8.8.1.1: the invocation is an identifier operand — BAL 10 + 5 = 15, + 1 = 16.
      *>   4 DISPLAY           §2023:14.9.11.4 GR3: the operand's character positions, "ACCOUNT ".
      *>   5 reference-mod     §2023:8.4.3.1.4 GR1g applies the modifier to the identifier on its left;
      *>                       §2023:8.4.3.3.4 GR5 takes positions 1..3 of "ACCOUNT " → "ACC".
      *>   6 chained           §2023:8.4.3.1.3 SR1 — identifier is defined recursively, so the temporary of one
      *>                       invocation is identifier-1 of the next: MAKE yields a fresh ACC, GETNAME
      *>                       yields "ACCOUNT ".
      *>   7 class-name        §2023:8.4.3.4.2's object-class-name-1 arm, through the factory method OPENACC
      *>                       (whose SELF "New" creates the account). New ITSELF is not inline-invocable:
      *>                       §2023:16.2 describes its RETURNING item with ACTIVE-CLASS, which §2023:8.4.3.4.3 SR4
      *>                       excludes (negative pb1548-inline-new-active-class; kb/Work PB1548).
      *>   8 relation          §2023:8.8.4.2.1 over two alphanumeric operands of equal size (§2023:8.8.4.2.3 SR2).
      *>   9 nested argument   the argument is itself Format 4; §2023:14.8.2.3.3 rule 2d (MOVE rules) governs the
      *>                       crossing, because the GR1 c) temporary is not a data item defined in any of
      *>                       §2023:14.9.23.3 SR9's sections and GR6 a)2 therefore assumes BY CONTENT.
      *>  10 expression arg     kb/Work PB1135 / decision R59: `(5 + 1)` is ONE argument, the arithmetic-expression-1
      *>                       of the printed brace (the spacing makes the + the binary operator, §2023:8.7.1) - 6 is
      *>                       added to BAL 15 (after 2 and 3) = 21.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB428IMI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB428ACC
           CLASS PB428FAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB428ACC.
       01 F1 USAGE OBJECT REFERENCE PB428FAC.
       01 W  PIC X(8).
       01 W3 PIC X(3).
       01 N  PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB428ACC "NEW" RETURNING A1.
           INVOKE PB428FAC "NEW" RETURNING F1.
           MOVE A1 :: "GETNAME" TO W.
           DISPLAY "1=" W.
           MOVE A1 :: "ADDTO" (10) TO N.
           DISPLAY "2=" N.
           COMPUTE N = A1 :: "ADDTO" (5) + 1.
           DISPLAY "3=" N.
           DISPLAY "4=" A1 :: "GETNAME".
           MOVE A1 :: "GETNAME" (1:3) TO W3.
           DISPLAY "5=" W3.
           MOVE F1 :: "MAKE" :: "GETNAME" TO W.
           DISPLAY "6=" W.
           MOVE PB428ACC :: "OPENACC" :: "GETNAME" TO W.
           DISPLAY "7=" W.
           IF A1 :: "GETNAME" = "ACCOUNT " THEN
               DISPLAY "8=YES"
           ELSE
               DISPLAY "8=NO"
           END-IF.
           MOVE A1 :: "ECHO" (A1 :: "GETNAME") TO W.
           DISPLAY "9=" W.
           MOVE A1 :: "ADDTO" (5 + 1) TO N.
           DISPLAY "10=" N.
           GOBACK.
       END PROGRAM PB428IMI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB428ACC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. OPENACC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NEW USAGE OBJECT REFERENCE PB428ACC.
       PROCEDURE DIVISION RETURNING LK-NEW.
       MAIN.
           INVOKE SELF "NEW" RETURNING LK-NEW.
       END METHOD OPENACC.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(8).
       PROCEDURE DIVISION RETURNING LK-NAME.
       MAIN.
           MOVE "ACCOUNT" TO LK-NAME.
       END METHOD GETNAME.
       METHOD-ID. ADDTO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-AMT PIC 9(4).
       01 LK-RES PIC 9(4).
       PROCEDURE DIVISION USING LK-AMT RETURNING LK-RES.
       MAIN.
           ADD LK-AMT TO BAL.
           MOVE BAL TO LK-RES.
       END METHOD ADDTO.
       METHOD-ID. ECHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-IN  PIC X(8).
       01 LK-OUT PIC X(8).
       PROCEDURE DIVISION USING LK-IN RETURNING LK-OUT.
       MAIN.
           MOVE LK-IN TO LK-OUT.
       END METHOD ECHO.
       END OBJECT.
       END CLASS PB428ACC.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB428FAC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB428ACC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-OBJ USAGE OBJECT REFERENCE PB428ACC.
       PROCEDURE DIVISION RETURNING LK-OBJ.
       MAIN.
           INVOKE PB428ACC "NEW" RETURNING LK-OBJ.
       END METHOD MAKE.
       END OBJECT.
       END CLASS PB428FAC.
*>--- test
*> id: pb1425_object_view
*> rules: [SR-8.4.3.1.3-1, SR-8.4.3.1.3-6, GR-8.4.3.1.4-1, SR-8.4.3.5.3-1, GR-8.4.3.5.4-1, GR-8.4.3.5.4-2, GR-8.4.3.5.4-3, GR-8.4.3.5.4-4, GR-8.4.3.5.4-5, GR-8.4.3.5.4-6, GR-8.4.3.5.4-7, FMT-8.4.3.1.2, FMT-8.4.3.5.2, FMT-14.9.29.2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1425 - the object-view, ISO 8.4.3.1.2 identifier Format 5 (8.4.3.5):
      *>   identifier-1 AS { [FACTORY OF] object-class-name-1 [ONLY] | interface-name-1 | UNIVERSAL }
      *> 8.4.3.5.4 GR1: "This reference of identifier-1 is treated at compile-time as though it had the
      *> description specified by the AS phrase"; GR2-GR6 check the object at run time and set
      *> EC-OO-CONFORMANCE (Table 13: fatal, "Failure for an object-view") when it does not conform;
      *> GR7: "If UNIVERSAL is specified ... The EC-OO-CONFORMANCE exception condition is not set to
      *> exist." 14.8.1 NOTE 3: the object-view's rules "are checked at runtime if exception condition
      *> EC-OO-CONFORMANCE is enabled" - enabled here, so each failing view is handled by the
      *> declarative and RESUME AT NEXT STATEMENT continues. 8.4.3.1.4 GR1 c) applies the view before
      *> the inline invocation operator (e), so U AS PB1425VD :: "GETNAME" invokes on the view.
      *> Expected values (derived from the rules, not from a run):
      *>   SET OA TO OU AS PB1425VA         OU holds a PB1425VD, a subclass (GR2)   -> DERIVED
      *>   INVOKE OU AS PB1425VD "SPEAK"    the INVOKE receiver                     -> DERIVED
      *>   OU AS PB1425VD :: "GETNAME"      the inline receiver                     -> VD-OBJ
      *>   OU AS PB1425VD ONLY              exactly that class (GR4)                -> DERIVED
      *>   OU AS PB1425VI                   PB1425VD implements it, inherited (GR6) -> DERIVED
      *>   OD AS UNIVERSAL                  no check (GR7)                          -> DERIVED
      *>   OD AS UNIVERSAL AS PB1425VA      a view of a view (8.4.3.1.3 SR1)        -> DERIVED
      *>   OFU AS FACTORY OF PB1425VA       PB1425VD's factory, a subclass's (GR3)  -> DERIVED
      *>   OFU AS FACTORY OF PB1425VD ONLY  exactly PB1425VD's factory (GR5)        -> DERIVED
      *>   SELF AS PB1425VA in a method     SELF is of class object (SR1)           -> DERIVED
      *>   INVOKE OU AS UNIVERSAL "SPEAK"   the universal (dynamic) receiver        -> DERIVED
      *>   RAISE OU AS PB1425VA             14.9.29.3 SR2 asks the class (PB1197)   -> RAISED-OBJECT
      *>   a NULL reference viewed          no object to check                      -> NULL-VIEW
      *>   a PB1425VX viewed as PB1425VA    not a subclass (GR2)        -> HANDLED=EC-OO-CONFORMANCE
      *>   a PB1425VD viewed ... ONLY       not exactly the class (GR4) -> HANDLED=EC-OO-CONFORMANCE
      *>   a PB1425VX viewed as PB1425VI    does not implement it (GR6) -> HANDLED=EC-OO-CONFORMANCE
      *>   PB1425VD's factory viewed as FACTORY OF PB1425VA ONLY (GR5) -> HANDLED=EC-OO-CONFORMANCE
       >>TURN EC-OO-CONFORMANCE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425V.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425VA
           CLASS PB1425VD
           CLASS PB1425VX
           INTERFACE PB1425VI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OU  USAGE OBJECT REFERENCE.
       01 OU2 USAGE OBJECT REFERENCE.
       01 OA  USAGE OBJECT REFERENCE PB1425VA.
       01 OD  USAGE OBJECT REFERENCE PB1425VD.
       01 OI  USAGE OBJECT REFERENCE PB1425VI.
       01 OFU USAGE OBJECT REFERENCE.
       01 OFA USAGE OBJECT REFERENCE FACTORY OF PB1425VA.
       01 W   PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-CONFORMANCE.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       R SECTION.
           USE AFTER EXCEPTION OBJECT PB1425VA.
       R-P.
           DISPLAY "RAISED-OBJECT".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE PB1425VD "NEW" RETURNING OD.
           SET OU TO OD.
           SET OA TO OU AS PB1425VA.
           INVOKE OA "SPEAK".
           INVOKE OU AS PB1425VD "SPEAK".
           MOVE OU AS PB1425VD :: "GETNAME" TO W.
           DISPLAY W.
           SET OD TO OU AS PB1425VD ONLY.
           INVOKE OD "SPEAK".
           SET OI TO OU AS PB1425VI.
           INVOKE OI "SPEAK".
           SET OU2 TO OD AS UNIVERSAL.
           INVOKE OU2 "SPEAK".
           SET OA TO OD AS UNIVERSAL AS PB1425VA.
           INVOKE OA "SPEAK".
           SET OFU TO PB1425VD.
           SET OFA TO OFU AS FACTORY OF PB1425VA.
           INVOKE OFA "NEW" RETURNING OA.
           INVOKE OA "SPEAK".
           SET OFA TO OFU AS FACTORY OF PB1425VD ONLY.
           INVOKE OFA "NEW" RETURNING OA.
           INVOKE OA "SPEAK".
           INVOKE OD "VIEWME".
           INVOKE OU AS UNIVERSAL "SPEAK".
           RAISE OU AS PB1425VA.
           SET OU TO NULL.
           SET OD TO OU AS PB1425VD.
           IF OD = NULL
               DISPLAY "NULL-VIEW"
           END-IF.
           INVOKE PB1425VX "NEW" RETURNING OU.
           SET OA TO OU AS PB1425VA.
           DISPLAY "AFTER-GR2".
           INVOKE PB1425VD "NEW" RETURNING OU.
           SET OA TO OU AS PB1425VA ONLY.
           DISPLAY "AFTER-GR4".
           INVOKE PB1425VX "NEW" RETURNING OU.
           SET OI TO OU AS PB1425VI.
           DISPLAY "AFTER-GR6".
           SET OFA TO OFU AS FACTORY OF PB1425VA ONLY.
           DISPLAY "AFTER-GR5".
           STOP RUN.
       END PROGRAM PB1425V.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1425VI.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE PB1425VI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425VA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB1425VI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB1425VI.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "BASE".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS PB1425VA.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425VD INHERITS FROM PB1425VA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425VA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "DERIVED".
       END METHOD SPEAK.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-NAME PIC X(8).
       PROCEDURE DIVISION RETURNING LK-NAME.
           MOVE "VD-OBJ" TO LK-NAME.
       END METHOD GETNAME.
       METHOD-ID. VIEWME.
       PROCEDURE DIVISION.
           INVOKE SELF AS PB1425VA "SPEAK".
       END METHOD VIEWME.
       END OBJECT.
       END CLASS PB1425VD.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425VX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB1425VX.
*>--- test
*> id: pb1425_object_property_identifier
*> rules: [SR-8.4.3.1.3-1, SR-8.4.3.1.3-7, SR-8.4.3.1.3-8, GR-8.4.3.1.4-1, SR-8.4.3.8.3-3, FMT-8.4.3.1.2, FMT-8.4.3.9.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1425 - identifier Format 7, property-name-1 OF identifier-3, whatever identifier-3 is.
      *>
      *> THE RULE. ISO/IEC 1989:2023 8.4.3.1.2 Format 7 is property-name-1 OF identifier-3, and 8.4.3.1.3 SR1:
      *> "that other identifier may be any of the formats for an identifier". 8.4.3.1.4 GR1 orders the parts:
      *> a) a qualified-data-name-with-subscript or a predefined-object reference, c) "an object-view applies to
      *> the identifier on the left", d) "OF for object properties applies the property-name on the left to the
      *> identifier on the right", g) the reference modifier last. 8.4.3.8.3 SR3 names the object of an
      *> object-property identifier as a home of SUPER; 8.4.3.8.4 GR1 "SELF and SUPER both reference the object
      *> that was used to invoke the method", GR3 starts SUPER's search at the inherited class, GR4 at
      *> object-class-name-1. 8.4.3.9.4 GR1/GR2: a sending property is its GET, a receiving one its SET.
      *>
      *> EXPECTED OUTPUT (each value derived from those rules):
      *>   SUB 00003 00100   MOVE 3 TO BAL OF AR(2): the subscript is identifier-3's (AR(2)), never the
      *>                     property value's; AR(1) still holds its VALUE 100.
      *>   QUAL 00007        BAL OF A OF T(2): identifier-3 is the qualified, subscripted A OF T(2).
      *>   CHAIN XYZ         NM OF NXT OF D: identifier-3 is the property NXT OF D, which references GA's
      *>                     object, whose NM was set to XYZ through NM OF GA.
      *>   INLINE XYZ        NXT OF D :: "GETNM": OF (d) applies before the inline invocation operator (e),
      *>                     so GETNM runs on the object the property NXT OF D references.
      *>   REFMOD BCD        NM OF AR(1) (2:3): the reference modifier applies last, to the value ABCDEF.
      *>   VIEW 00100        BAL OF U AS PB1425FA: U is universal; the view applies before OF (GR1 c) then d)).
      *>   VIEWQ             GA OF G AS PB1425FA: a qualified data name, so the view is of that item (GR1 a)
      *>                     then c)), and it references the same object as GA OF G.
      *>   FUNC 00005        BAL OF FUNCTION PB1425FF (5): the function returns a new object whose BAL is 5.
      *>   RECV 00100        INVOKE NXT OF D "SHOWBAL": a property is an identifier-1 of INVOKE too; the
      *>                     object NXT OF D references (GA's) shows its BAL.
      *>   SELF 00100 00008  in method SHOW of PB1425FA: BAL OF SELF read, then MOVE 8 TO BAL OF SELF
      *>                     and read again (the SET, then the GET, on the object SHOW runs on).
      *>   SELFN 00009       COMPUTE N = BAL OF SELF + 1 (an arithmetic operand).
      *>   OVR 00999         in PB1425FB (which overrides GET PROPERTY BAL to return 999): BAL OF SELF is
      *>                     the overriding accessor (GR2 - the run-time class's method).
      *>   SUPER 00100       BAL OF SUPER: the search starts at PB1425FA (GR3), whose accessor answers 100.
      *>   QSUPER 00100      BAL OF PB1425FA OF SUPER: GR4, the same class here.
      *>   SUPERSET 00042    MOVE 42 TO BAL OF SUPER, then BAL OF SUPER: SUPER's SET and GET.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB1425FF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425FA
           PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-SEED PIC 9.
       01 L-OBJ USAGE OBJECT REFERENCE PB1425FA.
       PROCEDURE DIVISION USING L-SEED RETURNING L-OBJ.
           INVOKE PB1425FA "NEW" RETURNING L-OBJ
           MOVE L-SEED TO BAL OF L-OBJ
           GOBACK.
       END FUNCTION PB1425FF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425FP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425FA
           CLASS PB1425FB
           FUNCTION PB1425FF
           PROPERTY BAL
           PROPERTY NM
           PROPERTY NXT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 A USAGE OBJECT REFERENCE PB1425FA OCCURS 2.
       01 T TYPE TT.
       01 RT TYPEDEF STRONG.
          05 AR USAGE OBJECT REFERENCE PB1425FA OCCURS 2.
       01 R TYPE RT.
       01 GT TYPEDEF STRONG.
          05 GA USAGE OBJECT REFERENCE PB1425FA.
       01 G TYPE GT.
       01 D USAGE OBJECT REFERENCE PB1425FA.
       01 B USAGE OBJECT REFERENCE PB1425FB.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1425FA "NEW" RETURNING D
           INVOKE PB1425FA "NEW" RETURNING AR(1)
           INVOKE PB1425FA "NEW" RETURNING AR(2)
           INVOKE PB1425FA "NEW" RETURNING GA OF G
           INVOKE PB1425FA "NEW" RETURNING A OF T(2)
           INVOKE PB1425FB "NEW" RETURNING B
           SET U TO D
           MOVE 3 TO BAL OF AR(2)
           DISPLAY "SUB " BAL OF AR(2) " " BAL OF AR(1)
           MOVE 7 TO BAL OF A OF T(2)
           DISPLAY "QUAL " BAL OF A OF T(2)
           SET NXT OF D TO GA OF G
           MOVE "XYZ" TO NM OF GA OF G
           DISPLAY "CHAIN " NM OF NXT OF D
           DISPLAY "INLINE " NXT OF D :: "GETNM"
           DISPLAY "REFMOD " NM OF AR(1) (2:3)
           DISPLAY "VIEW " BAL OF U AS PB1425FA
           IF GA OF G AS PB1425FA = GA OF G
               DISPLAY "VIEWQ"
           END-IF
           DISPLAY "FUNC " BAL OF FUNCTION PB1425FF (5)
           INVOKE NXT OF D "SHOWBAL"
           INVOKE D "SHOW"
           INVOKE B "SHOW2"
           GOBACK.
       END PROGRAM PB1425FP.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425FA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB1425FA
           PROPERTY BAL.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BAL PIC 9(5) VALUE 100 PROPERTY.
       01 NM PIC X(6) VALUE "ABCDEF" PROPERTY.
       01 NXT USAGE OBJECT REFERENCE PB1425FA PROPERTY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETNM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC X(6).
       PROCEDURE DIVISION RETURNING LN.
           MOVE NM TO LN.
       END METHOD GETNM.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWBAL.
       PROCEDURE DIVISION.
           DISPLAY "RECV " BAL.
       END METHOD SHOWBAL.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9(5).
       PROCEDURE DIVISION.
           DISPLAY "SELF " BAL OF SELF WITH NO ADVANCING
           MOVE 8 TO BAL OF SELF
           DISPLAY " " BAL OF SELF
           COMPUTE N = BAL OF SELF + 1
           DISPLAY "SELFN " N.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1425FA.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425FB INHERITS FROM PB1425FA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425FA
           PROPERTY BAL.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY BAL OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 9(5).
       PROCEDURE DIVISION RETURNING LB.
           MOVE 999 TO LB.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW2.
       PROCEDURE DIVISION.
           DISPLAY "OVR " BAL OF SELF
           DISPLAY "SUPER " BAL OF SUPER
           DISPLAY "QSUPER " BAL OF PB1425FA OF SUPER
           MOVE 42 TO BAL OF SUPER
           DISPLAY "SUPERSET " BAL OF SUPER.
       END METHOD SHOW2.
       END OBJECT.
       END CLASS PB1425FB.
*>--- test
*> id: pb1425_predefined_object_operands
*> rules: [SR-8.4.3.1.3-1, SR-8.4.3.1.3-7, SR-8.4.3.8.3-7, AR-15.3-11, FMT-8.4.3.1.2, FMT-8.4.3.8.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1425 - SELF and the object-view as identifiers in every SENDING position, not only as an INVOKE
      *> receiver, a SET Format-5 sender or a RAISE operand.
      *>
      *> THE RULES. ISO/IEC 1989:2023 8.4.3.1.3 SR1: "whenever the format for an identifier allows another identifier
      *> to be specified, that other identifier may be any of the formats for an identifier"; 8.4.3.1.2 Format 5 is the
      *> object-view and Format 6 SELF / [object-class-name-1 OF] SUPER. 8.4.3.8.3 SR7: "SELF and SUPER are both
      *> implicitly described as class object and category object reference"; 8.4.3.8.4 GR1: they "reference the
      *> object that was used to invoke the method". 8.8.4.2.15: "An operand of class object may be compared with
      *> another operand of class object" (reference identity). 14.9.18.3 SR4 / 14.9.14.3 SR5: the RAISING phrase's
      *> identifier-1 "shall be an object reference" - any identifier format that is one.
      *>
      *> THE CLASSES. PB1425PA defines TAKE (a universal formal), TAKEV (a BY VALUE formal described PB1425PA), ISME
      *> (returns Y when its argument is SELF), SPEAK (ANIMAL), WORK1 and WORK2 (raise SELF), and a factory method FCMP.
      *> PB1425PB INHERITS FROM PB1425PA, overrides SPEAK (DOG) and defines DOIT. The program makes a PB1425PB.
      *>
      *> EXPECTED OUTPUT, line by line:
      *>   EQ1, EQ2   O and A were SET TO SELF, so each references the object SELF references (8.8.4.2.15).
      *>   EQ3        O AS PB1425PA (a view, 8.4.3.5.4 GR1) references that object too.
      *>   NN         SELF is not NULL: it references the object DOIT was invoked on.
      *>   EV         EVALUATE SELF WHEN O selects the first WHEN (a relation of class object operands).
      *>   TOOK DOG   (twice) USING SELF and USING BY CONTENT SELF pass the object; TAKE invokes SPEAK on it, and the
      *>              object is a PB1425PB, so the override runs (8.4.3.8.4 GR2's runtime-class binding).
      *>   TOOKV DOG  USING BY VALUE SELF into the PB1425PA formal.
      *>   TOOK DOG   USING BY CONTENT O AS PB1425PB - the view is an identifier-5 of class object.
      *>   TOOKV DOG  USING BY VALUE O AS PB1425PA.
      *>   Y, Y       SELF :: "ISME" (SELF) and SELF :: "ISME" (A AS UNIVERSAL) - inline-invocation arguments.
      *>   LEN        FUNCTION LENGTH(SELF) = FUNCTION LENGTH(O): SELF is a 15.3 type-11 Object argument ("An object
      *>              reference shall be specified; the predefined object reference SUPER shall not be specified").
      *>   FEQ        in the factory method FCMP, SELF is the factory object; F was SET TO it.
      *>   HANDLED SAME  (twice) WORK1 does GOBACK RAISING SELF and WORK2 EXIT METHOD RAISING U AS PB1425PA (U holds
      *>   AFTER-n       SELF); the declarative receives that object as EXCEPTION-OBJECT (14.9.18.4 GR1 b) 2.), it
      *>              is the program's OB, and control returns after the INVOKE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425PM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425PA
           CLASS PB1425PB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE PB1425PB.
       01 X USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER EXCEPTION OBJECT PB1425PA.
       ERR-P.
           SET X TO EXCEPTION-OBJECT
           IF X = OB DISPLAY "HANDLED SAME" ELSE DISPLAY "HANDLED OTHER"
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE PB1425PB "NEW" RETURNING OB
           INVOKE OB "DOIT"
           INVOKE PB1425PA "FCMP"
           INVOKE OB "WORK1"
           DISPLAY "AFTER-1"
           INVOKE OB "WORK2"
           DISPLAY "AFTER-2"
           GOBACK.
       END PROGRAM PB1425PM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425PA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB1425PA.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FCMP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF PB1425PA.
       PROCEDURE DIVISION.
           SET F TO SELF
           IF F = SELF DISPLAY "FEQ" ELSE DISPLAY "FNE" END-IF.
       END METHOD FCMP.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING P.
           DISPLAY "TOOK"
           INVOKE P "SPEAK".
       END METHOD TAKE.
       METHOD-ID. TAKEV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE PB1425PA.
       PROCEDURE DIVISION USING BY VALUE P.
           DISPLAY "TOOKV"
           INVOKE P "SPEAK".
       END METHOD TAKEV.
       METHOD-ID. ISME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE.
       01 R PIC X.
       PROCEDURE DIVISION USING P RETURNING R.
           IF P = SELF MOVE "Y" TO R ELSE MOVE "N" TO R END-IF.
       END METHOD ISME.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL".
       END METHOD SPEAK.
       METHOD-ID. WORK1.
       PROCEDURE DIVISION RAISING PB1425PA.
           GOBACK RAISING SELF.
       END METHOD WORK1.
       METHOD-ID. WORK2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RAISING PB1425PA.
           SET U TO SELF
           EXIT METHOD RAISING U AS PB1425PA.
       END METHOD WORK2.
       END OBJECT.
       END CLASS PB1425PA.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425PB INHERITS FROM PB1425PA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425PA
           CLASS PB1425PB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "DOG".
       END METHOD SPEAK.
       METHOD-ID. DOIT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 A USAGE OBJECT REFERENCE PB1425PA.
       01 W PIC X.
       01 L1 PIC 9(4).
       01 L2 PIC 9(4).
       PROCEDURE DIVISION.
           SET O TO SELF
           SET A TO SELF
           IF O = SELF DISPLAY "EQ1" END-IF
           IF SELF = A DISPLAY "EQ2" END-IF
           IF O AS PB1425PA = SELF DISPLAY "EQ3" END-IF
           IF NOT SELF = NULL DISPLAY "NN" END-IF
           EVALUATE SELF
             WHEN O DISPLAY "EV"
             WHEN OTHER DISPLAY "EV-BAD"
           END-EVALUATE
           INVOKE SELF "TAKE" USING SELF
           INVOKE SELF "TAKE" USING BY CONTENT SELF
           INVOKE SELF "TAKEV" USING BY VALUE SELF
           INVOKE SELF "TAKE" USING BY CONTENT O AS PB1425PB
           INVOKE SELF "TAKEV" USING BY VALUE O AS PB1425PA
           MOVE SELF :: "ISME" (SELF) TO W
           DISPLAY W
           MOVE SELF :: "ISME" (A AS UNIVERSAL) TO W
           DISPLAY W
           COMPUTE L1 = FUNCTION LENGTH(SELF)
           COMPUTE L2 = FUNCTION LENGTH(O)
           IF L1 = L2 DISPLAY "LEN" END-IF.
       END METHOD DOIT.
       END OBJECT.
       END CLASS PB1425PB.
*>--- test
*> id: pb1021_address_identifier_operands
*> rules: [SR-8.4.3.1.3-10, SR-14.9.23.3-9, SR-14.9.23.3-19]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB1021 - an ADDRESS-IDENTIFIER as a relation operand and
      *> as an INVOKE argument (the twins of PB239's CALL argument).
      *> 8.4.3.1.2 identifier Format 9 makes ADDRESS OF identifier-1
      *> (8.4.3.11) and ADDRESS OF PROGRAM (8.4.3.13) identifiers, and
      *> 8.4.3.11.4 GR1 / 8.4.3.13.4 GR1 make each "a unique data item of
      *> class pointer". So 8.8.4.2.2 Format 3 (identifier-3 = identifier-4)
      *> admits it, and 14.9.23.3 SR9: "Identifier-3 shall be an
      *> address-identifier or shall reference a data item defined in the
      *> file, working-storage, local-storage, or linkage section"; SR19:
      *> "If identifier-3 references an address-identifier, identifier-3 is
      *> a sending operand". Before PB1021 every relation and INVOKE below
      *> was a COBOL0001 parse error.
      *> Expected values: 8.8.4.2.16 "The operands are equal if they
      *> reference the same address" - so ADDRESS OF X equals a pointer SET
      *> to ADDRESS OF X and differs from ADDRESS OF Y; the method returns
      *> the pointer value it received, so each phrase (none, BY REFERENCE,
      *> BY CONTENT, the 8.4.3.4 inline form) must hand back ADDRESS OF the
      *> argument's item, and the method's SET LP TO NULL cannot reach the
      *> caller (SR19 - a sending operand). ADDRESS OF PROGRAM names this
      *> program, which is locatable, so it is not NULL (8.4.3.13.4 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1021AI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1021K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4) VALUE "ABCD".
       01 Y PIC X(4) VALUE "WXYZ".
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 R PIC X(4).
       01 O USAGE OBJECT REFERENCE PB1021K.
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF X.
           IF P = ADDRESS OF X DISPLAY "REL-1 EQ" ELSE DISPLAY "REL-1 NE".
           IF ADDRESS OF X = P DISPLAY "REL-2 EQ" ELSE DISPLAY "REL-2 NE".
           IF P = ADDRESS OF Y DISPLAY "REL-3 EQ" ELSE DISPLAY "REL-3 NE".
           IF P NOT = ADDRESS OF Y
               DISPLAY "REL-4 NE" ELSE DISPLAY "REL-4 EQ".
           IF ADDRESS OF X <> ADDRESS OF Y
               DISPLAY "REL-5 NE" ELSE DISPLAY "REL-5 EQ".
           IF P = ADDRESS OF Y OR ADDRESS OF X
               DISPLAY "REL-6 ABBREVIATED" ELSE DISPLAY "REL-6 NONE".
           SET PP TO ENTRY "PB1021AI".
           IF PP = ADDRESS OF PROGRAM "PB1021AI"
               DISPLAY "REL-7 EQ" ELSE DISPLAY "REL-7 NE".
           IF ADDRESS OF PROGRAM "PB1021AI" = NULL
               DISPLAY "REL-8 NULL" ELSE DISPLAY "REL-8 NOT-NULL".
           INVOKE PB1021K "NEW" RETURNING O.
           INVOKE O "ECHO" USING ADDRESS OF X RETURNING Q.
           IF Q = ADDRESS OF X DISPLAY "INV-1 OK" ELSE DISPLAY "INV-1 BAD".
           INVOKE O "ECHO" USING BY REFERENCE ADDRESS OF Y RETURNING Q.
           IF Q = ADDRESS OF Y DISPLAY "INV-2 OK" ELSE DISPLAY "INV-2 BAD".
           INVOKE O "ECHO" USING BY CONTENT ADDRESS OF X RETURNING Q.
           IF Q = ADDRESS OF X DISPLAY "INV-3 OK" ELSE DISPLAY "INV-3 BAD".
           IF O :: "ECHO" (ADDRESS OF Y) = ADDRESS OF Y
               DISPLAY "INV-4 OK" ELSE DISPLAY "INV-4 BAD".
           INVOKE O "WHICH" USING ADDRESS OF PROGRAM "PB1021AI"
               RETURNING R.
           DISPLAY "INV-5 " R.
           GOBACK.
       END PROGRAM PB1021AI.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1021K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ECHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       01 LR USAGE POINTER.
       PROCEDURE DIVISION USING LP RETURNING LR.
           SET LR TO LP.
           SET LP TO NULL.
           GOBACK.
       END METHOD ECHO.
       METHOD-ID. WHICH.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LPP USAGE PROGRAM-POINTER.
       01 LR PIC X(4).
       PROCEDURE DIVISION USING LPP RETURNING LR.
           IF LPP = NULL MOVE "NULL" TO LR ELSE MOVE "PROG" TO LR.
           GOBACK.
       END METHOD WHICH.
       END OBJECT.
       END CLASS PB1021K.
*>--- test
*> id: pb10_function_identifier_sending
*> rules: [SR-8.4.3.1.3-2, SR-14.9.20.3-8, SR-14.9.32.3-2, SR-14.9.51.3-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB10 - a FUNCTION-IDENTIFIER in the identifier-N SENDING positions that rejected it outright.
      *> 8.4.3.1.2 Format 1 makes a function-identifier an IDENTIFIER, and 8.4.3.2.3 SR1 bars one ONLY from a
      *> RECEIVING operand - so every SENDING position admits one. The grammar reached functionCall from just
      *> four rules, so these were COBOL0001 "no viable alternative" on legal source.
      *>
      *> Each position below is one the STANDARD ITSELF defines as a MOVE sending item, which is why they are
      *> fixed together and why the operand admits exactly what a MOVE sender admits:
      *>   14.9.51.4 GR5a - WRITE   ... FROM identifier-1  ==  MOVE identifier-1 TO record-name-1
      *>   14.9.35.4      - REWRITE ... FROM identifier-1  ==  the same MOVE
      *>   14.9.32.4      - RELEASE ... FROM identifier-1  ==  the same MOVE
      *>   14.9.20.3 SR4  - INITIALIZE ... REPLACING ... BY identifier-2, "the SENDING item" of a MOVE
      *>
      *> All four bind through the ONE WriteSource / operand helper rather than four call sites, so the next
      *> FROM phrase inherits the arm instead of re-deriving it.
      *>
      *> ⛔ INSPECT IS THE ONE POSITION THE GRAMMAR CANNOT DECIDE ALONE, and it is now covered - identifier-1
      *> is a SENDING operand only in Format 1 (TALLYING). Derived rather than assumed: 14.9.22.4 GR1 concedes
      *> only that "for purposes of determining its length, identifier-1 is treated as a sending data item" - a
      *> SCOPED concession that would be unnecessary if it were generally sending; GR7 has each match "tallied
      *> (format 1) or replaced by literal-3 (format 2)"; and GR20 makes Format 4 execute AS a Format 2 over the
      *> same identifier-1. So Formats 2/3/4 MODIFY it and 8.4.3.2.3 SR1 bars a function-identifier there.
      *> The grammar admits and the BINDER screens per format (COBOL1632); the three rejections are pinned by
      *> pb10-inspect-fn-replacing / -converting / -tallying-replacing.
      *> ⚠ THE THIRD OF THOSE IS THE ONE THAT MATTERS: a screen keyed on "TALLYING present => Format 1" would
      *> wrongly ACCEPT Format 3. The screen keys on REPLACING-or-CONVERTING present, which is also exactly the
      *> emitter's existing `mutated` flag - one fact, not two representations of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB10FNSEND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb10_fn.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT SF ASSIGN TO "pb10_fn_sort.tmp".
           SELECT OF1 ASSIGN TO "pb10_fn_out.dat"
               ORGANIZATION IS LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC PIC X(8).
       SD SF.
       01 SREC PIC X(8).
       FD OF1.
       01 OREC PIC X(8).
       WORKING-STORAGE SECTION.
       01 A PIC X(8) VALUE "abcdefgh".
       01 T PIC X(8).
       01 CNT PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
      *> WRITE ... FROM - 15.97.3 r1 upper-cases "abcdefgh" to "ABCDEFGH", and GR5a moves that to the record.
           OPEN OUTPUT F
           WRITE FREC FROM FUNCTION UPPER-CASE(A)
           CLOSE F
           OPEN INPUT F
           READ F INTO T
           CLOSE F
           DISPLAY "WRITE-FROM=" T

      *> INITIALIZE ... REPLACING ... BY - the same sending operand, via 14.9.20.3 SR4.
           MOVE SPACES TO T
           INITIALIZE T REPLACING ALPHANUMERIC BY FUNCTION UPPER-CASE(A)
           DISPLAY "INIT-BY=" T

      *> INSPECT identifier-1, FORMAT 1 (TALLYING) - the SENDING format, so a function-identifier is legal.
      *> 15.97.3 r1 upper-cases "abcdefgh"; TALLYING counts the two characters "C" and "D" in "ABCDEFGH", which
      *> the lower-case source would NOT match - so this also proves the function is actually evaluated rather
      *> than the raw item being inspected.
           MOVE 0 TO CNT
           INSPECT FUNCTION UPPER-CASE(A) TALLYING CNT FOR ALL "C"
           INSPECT FUNCTION UPPER-CASE(A) TALLYING CNT FOR ALL "D"
           DISPLAY "INSPECT-TALLY=" CNT

      *> RELEASE ... FROM - the SORT path, which reaches the same helper through a different binder.
           SORT SF ASCENDING KEY SREC
               INPUT PROCEDURE IS FEED-SORT
               GIVING OF1
           OPEN INPUT OF1
           READ OF1 INTO T
           CLOSE OF1
           DISPLAY "RELEASE-FROM=" T
           GOBACK.

       FEED-SORT.
           RELEASE SREC FROM FUNCTION LOWER-CASE("ABCDEFGH").
END PROGRAM PB10FNSEND.
*>--- test
*> id: pb1455-subscript-before-qualifier
*> rules: [SR-8.4.3.1.3-3, FMT-8.4.2.2.2]
*> portable: unverified
*>---
      *> kb/Work PB1455 (+PB1426). ISO 8.4.2.3.2 Format 1 is `qualified-data-name-1 [ ( subscript ... ) ]`: every
      *> qualifier precedes the subscripts. 8.4.3.1.2 Format 3 is `identifier-1 reference-modifier-1`: the reference
      *> modifier follows the whole identifier. No edition prints a subscript or reference modifier BETWEEN
      *> qualifiers, and no dialect this compiler declares owns it, so each line below is refused COBOL2776 at
      *> every edition and strictness: a data reference (E (2) OF T, S (2:2) OF G) and a subscript's own identifier
      *> inside a SUBSCRIPT-mode capture (X (E (1) OF T)). The conforming spellings are E OF T (2), S OF G (2:2)
      *> and X (E OF T (1)) (positive 85/pb1455_qualified_subscripted_subscript).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1455N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T.
             10 E PIC 9 OCCURS 3.
          05 S PIC X(4) VALUE "ABCD".
       01 XS.
          05 X PIC X(4) OCCURS 3.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 2 TO E (2) OF T
           DISPLAY S (2:2) OF G
           DISPLAY X (E (1) OF T)
           STOP RUN.
*>--- test
*> id: pb1407-address-of-ref-mod-leftmost-position-omitted
*> rules: [SR-8.4.3.1.3-4]
*> portable: unverified
*>---
*> kb/Work PB1407. ISO 8.4.3.11.3 SR4 a) speaks of "subscripting and reference modification in identifier-1", so a
*> reference-modified ADDRESS OF operand is legal (W (3:2) below), but the reference modification is the 8.4.3.3.2 format
*> identifier-1( leftmost-position : [ length ] ) and its leftmost-position is required: ADDRESS OF W (:2) is refused
*> COBOL2876 by the ONE reader of the captured modifier, with no second COBOL0869 ("mis-subscripted") on top of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1407AON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(8) VALUE "ABCDEFGH".
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET P TO ADDRESS OF W (3:2)
           SET P TO ADDRESS OF W (:2)
           STOP RUN.
*>--- test
*> id: pb1407-ref-mod-leftmost-position-omitted
*> rules: [SR-8.4.3.1.3-4, FMT-8.4.3.3.2]
*> portable: unverified
*>---
*> kb/Work PB1407 / PB1458. ISO 8.4.3.3.2 prints the reference-modification general format identifier-1( leftmost-position :
*> [ length ] ): only the LENGTH is bracketed, so the leftmost-position is required and a colon cannot lead. X (:2), X (: 2)
*> and X (:) are refused COBOL2876 on every surface that reads a reference modifier: a sending operand (DISPLAY), a
*> RECEIVING operand (MOVE ... TO X (:2) used to be dropped from its statement with no diagnostic at all) and a relation
*> operand (the last two used to draw only the COBOL2362 internal-error net). X (1:2) and X (3:) are the legal spellings.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1407RMN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "ABCDEF".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY X (1:2)
           DISPLAY X (3:)
           DISPLAY X (:2)
           MOVE "ZZ" TO X (: 2)
           IF X (:) = "AB"
               DISPLAY "EQ"
           END-IF
           STOP RUN.
*>--- test
*> id: pb1430-inline-invocation-empty-arguments
*> rules: [SR-8.4.3.1.3-5, FMT-8.4.3.4.2]
*> portable: unverified
*>---
      *> kb/Work PB1430 - ISO 8.4.3.4.2 general format (rendered from the
      *> canonical PDF page 163, printed folio 133):
      *>   {object-class-name-1 | identifier-1} :: literal-1
      *>     [ ( {arithmetic-expression-1 | boolean-expression-1 |
      *>          identifier-2 | literal-2 | OMITTED} ... ) ]
      *> The BRACKET makes the whole parenthesised group optional, but the
      *> argument forms sit in BRACES whose ellipsis repeats them INSIDE
      *> the one pair, and 5.2.6.3 says one alternative of a brace group
      *> "shall be explicitly specified". So a written pair holds at least
      *> one argument, and A1 :: "GETNAME" ( ) is no spelling the format
      *> prints. It used to compile and run (W=ACCOUNT). COBOL2994.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1430N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1430N1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A1 USAGE OBJECT REFERENCE PB1430N1C.
       01 W  PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1430N1C "NEW" RETURNING A1.
           MOVE A1 :: "GETNAME" ( ) TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PB1430N1.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1430N1C INHERITS FROM BASE.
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
       END CLASS PB1430N1C.
*>--- test
*> id: pb922_exception_object_reference
*> rules: [SR-8.4.3.1.3-7, SR-8.4.3.6.3-1, SR-8.4.3.6.3-2, FMT-8.4.3.6.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB922 - EXCEPTION-OBJECT IS A NAME THE STANDARD DECLARES, AND IT RESOLVES EVERYWHERE, NOT ONLY
      *> INSIDE SET. Every expected line below is derived from the rule text, never from a run.
      *>
      *> ISO 8.4.3.6.3 SR2 - "EXCEPTION-OBJECT is implicitly described as class object and category object
      *>   reference, as an external data item, and as a universal object reference." No data description entry
      *>   declares the name, so a compiler whose resolver does not know it answers "'EXCEPTION-OBJECT' is not
      *>   defined" about a name the standard itself declares - which is what this case exists to forbid.
      *> ISO 8.4.3.6.4 GR1 - "EXCEPTION-OBJECT references the current exception object. If an exception object
      *>   is not associated with the current exception, EXCEPTION-OBJECT is set to null."
      *> ISO 8.4.3.6.4 GR2 - "There is one instance of EXCEPTION-OBJECT in a run unit."
      *>
      *> This is the INTRODUCING edition: the object-orientation facility, and with it the predefined object
      *> reference and the 8.9 reservation of the word, arrived in COBOL-2002. The '85 counterpart is
      *> conformance-suite/cases/_unassigned/pb922_exception_object_user_word_85.cob, where the same spelling is an ORDINARY
      *> user-defined word; the receiving refusal is conformance-suite/cases/8.4.3.6-EXCEPTION-OBJECT/pb922-exception-object-receiving.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC:
      *>
      *> SR2-NULL=YES      `IF EXCEPTION-OBJECT = NULL` is a SENDING reference in a relation condition - legal
      *>                   source by SR2's implicit description, and refused as "not defined" by a resolver that
      *>                   does not know the name. No statement in this program raises an exception, so no
      *>                   exception object is associated with the current exception and GR1 makes the reference
      *>                   null: YES.
      *> GR1-COPY=NULL     `SET U TO EXCEPTION-OBJECT` copies that same null reference into a universal object
      *>                   reference (14.9.39.4 GR14), so U is null too.
      *> GR2-ONE=SAME      GR2 gives the run unit ONE instance, so a second reference to it - here compared
      *>                   against the register itself in a relation condition, a second sending position -
      *>                   denotes the same object reference: SAME.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB922EXOBJ02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U             USAGE OBJECT REFERENCE.
       01 V             USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           IF EXCEPTION-OBJECT = NULL
              DISPLAY "SR2-NULL=YES"
           ELSE
              DISPLAY "SR2-NULL=NO"
           END-IF

           SET U TO EXCEPTION-OBJECT
           IF U = NULL
              DISPLAY "GR1-COPY=NULL"
           ELSE
              DISPLAY "GR1-COPY=SET"
           END-IF

           SET V TO EXCEPTION-OBJECT
           IF V = EXCEPTION-OBJECT
              DISPLAY "GR2-ONE=SAME"
           ELSE
              DISPLAY "GR2-ONE=DIFFERENT"
           END-IF
           GOBACK.
END PROGRAM PB922EXOBJ02.
