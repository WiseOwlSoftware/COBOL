*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: message-tag-call-returning
*> rules: [GR-14.8.3.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-1 - a program whose RETURNING item is a message tag (14.2.2 admits a linkage item
      *> as the returning item; the delivery is a SET of the activated returning item into the activating one,
      *> 14.8.3.3 1): "the conformance rules are the same as if a SET statement were performed in the activated runtime
      *> element with the returning item" (cite.py --check 14.8.3.3 OK, 1). Before the fix the generated delivery
      *> bound no overload and Roslyn refused the program (CS0315). The callee sets its returning item to NULL, so the
      *> caller's tag is NULL after the call.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAGRETCALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 USAGE MESSAGE-TAG.
       PROCEDURE DIVISION.
       MAIN.
           CALL "MSGTAGRETSUB" RETURNING T1
           IF T1 = NULL
              DISPLAY "RETURNED NULL"
           END-IF
           GOBACK.
       END PROGRAM MSGTAGRETCALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAGRETSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-R USAGE MESSAGE-TAG.
       PROCEDURE DIVISION RETURNING L-R.
       MAIN.
           SET L-R TO NULL
           GOBACK.
       END PROGRAM MSGTAGRETSUB.
*>--- test
*> id: pb1164-call-returning-superclass-into-subclass
*> rules: [GR-14.8.3.3-1]
*> portable: unverified
*>---
*> ISO 1989:2023 14.8.3.3 rule 1: the conformance of a returning item is that of a SET statement from the activated
*> returning item (the sender, here described N1164BASE) into the activating one (the receiver, here described
*> N1164DERV). SET SR12 a)2. admits a sender of the receiver's class or a SUBCLASS of it, so a SUPERCLASS-typed
*> sender into a subclass-typed receiver is not admitted: COBOL1736 names 14.8.3.3. (The widening direction,
*> subclass into superclass or universal, is the positive half conformance-suite/cases/14.8.3.3-Elementary-items/pb1164_call_returning_set_rule.cob.)
IDENTIFICATION DIVISION.
CLASS-ID. N1164BASE INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. WHO.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "BASE".
END METHOD WHO.
END OBJECT.
END CLASS N1164BASE.

IDENTIFICATION DIVISION.
CLASS-ID. N1164DERV INHERITS FROM N1164BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS N1164BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. WHO OVERRIDE.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "DERIVED".
END METHOD WHO.
END OBJECT.
END CLASS N1164DERV.

IDENTIFICATION DIVISION.
PROGRAM-ID. N1164MAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS N1164BASE
    CLASS N1164DERV.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D USAGE OBJECT REFERENCE N1164DERV.
PROCEDURE DIVISION.
MAIN-P.
    CALL "N1164MKR" AS NESTED RETURNING D.
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. N1164MKR.
DATA DIVISION.
LINKAGE SECTION.
01 L-O USAGE OBJECT REFERENCE N1164BASE.
PROCEDURE DIVISION RETURNING L-O.
P.
    INVOKE N1164BASE "NEW" RETURNING L-O.
    GOBACK.
END PROGRAM N1164MKR.
END PROGRAM N1164MAIN.
*>--- test
*> id: pb1164_call_returning_set_rule
*> rules: [GR-14.8.3.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 14.8.3.3 rule 1: "If the returning item in the activated element is not described with an
      *> ACTIVE-CLASS phrase, the conformance rules are the same as if a SET statement were performed in the
      *> activated runtime element with the returning item in the activated element as the sending operand and
      *> the corresponding returning item in the activating element as the receiving operand", and 14.9.4.3 SR25
      *> imports 14.8.3 into a Format-2 CALL. SET SR12 a)2. admits a sender of a SUBCLASS into a receiver of the
      *> class, and SR8 constrains nothing for a universal receiver. The activated program returns an object
      *> reference described P1164DERV (a subclass of P1164BASE):
      *>   CLASS - into a receiver described P1164BASE: conforms, and INVOKE reaches the overriding method, DERIVED.
      *>   UNIV  - into a universal receiver: conforms (SR8), and INVOKE reaches the same method, DERIVED.
      *> 8.4.3.2.4 GR1 gives a function-identifier's temporary the RETURNING item's description with no category
      *> excluded, so an object-reference result is a legal function-identifier too:
      *>   FOBJ  - a function returning a new object compares NOT = NULL.
      *>   FNUL  - a function returning NULL compares = NULL.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. P1164FOBJ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1164DERV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-O USAGE OBJECT REFERENCE P1164DERV.
       PROCEDURE DIVISION USING L-X RETURNING L-O.
       P.
           INVOKE P1164DERV "NEW" RETURNING L-O.
           GOBACK.
       END FUNCTION P1164FOBJ.

       IDENTIFICATION DIVISION.
       FUNCTION-ID. P1164FNUL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1164DERV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-O USAGE OBJECT REFERENCE P1164DERV.
       PROCEDURE DIVISION USING L-X RETURNING L-O.
       P.
           SET L-O TO NULL.
           GOBACK.
       END FUNCTION P1164FNUL.
       IDENTIFICATION DIVISION.
       CLASS-ID. P1164BASE INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "BASE".
       END METHOD WHO.
       END OBJECT.
       END CLASS P1164BASE.

       IDENTIFICATION DIVISION.
       CLASS-ID. P1164DERV INHERITS FROM P1164BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1164BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DERIVED".
       END METHOD WHO.
       END OBJECT.
       END CLASS P1164DERV.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1164MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1164BASE
           CLASS P1164DERV
           FUNCTION P1164FOBJ
           FUNCTION P1164FNUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE P1164BASE.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "P1164MKR" AS NESTED RETURNING B.
           INVOKE B "WHO".
           CALL "P1164MKR" AS NESTED RETURNING U.
           INVOKE U "WHO".
           IF FUNCTION P1164FOBJ(1) NOT = NULL DISPLAY "FOBJ=OBJECT"
               ELSE DISPLAY "FOBJ=NULL".
           IF FUNCTION P1164FNUL(1) = NULL DISPLAY "FNUL=NULL"
               ELSE DISPLAY "FNUL=OBJECT".
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1164MKR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-O USAGE OBJECT REFERENCE P1164DERV.
       PROCEDURE DIVISION RETURNING L-O.
       P.
           INVOKE P1164DERV "NEW" RETURNING L-O.
           GOBACK.
       END PROGRAM P1164MKR.
       END PROGRAM P1164MAIN.

*>--- test
*> id: pb6717-invoke-returning-cites-2002
*> rules: [GR-14.8.3.3-1]
*> portable: unverified
*>---
*> ISO/IEC 1989:2002 14.7.2.2 (the returning-items clause COBOL-2023 numbers §2023:14.8.3.3) rule 1: an object-reference
*> returning item not described ACTIVE-CLASS conforms "the same as if a SET statement were performed in the activated
*> runtime element with the returning item in the activated element as the sending operand". The standard class BASE's
*> New returns an object of the class it is invoked on (N6717A), and §2002:14.8.35.2 SR12a admits into a receiver
*> described with a class-name (N6717B) only a sender of that class or a subclass of it: N6717A is neither, so the INVOKE
*> RETURNING does not conform (§2002:14.8.22.3 GR8 places the result into identifier-4). The refusal can fail two ways:
*> not refused at all, or refused citing another edition's clause in place of §2002:14.7.2.2 (kb/Work PB6717, the
*> COBOL-2002 number of the rule; the 2014 twin is pb6717-invoke-returning-cites-2014).
IDENTIFICATION DIVISION.
CLASS-ID. N6717A INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
END OBJECT.
END CLASS N6717A.

IDENTIFICATION DIVISION.
CLASS-ID. N6717B INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
END OBJECT.
END CLASS N6717B.

IDENTIFICATION DIVISION.
PROGRAM-ID. N6717MAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS N6717A
    CLASS N6717B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 OB USAGE OBJECT REFERENCE N6717B.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE N6717A "New" RETURNING OB.
    STOP RUN.
END PROGRAM N6717MAIN.
*>--- test
*> id: pb6717-invoke-returning-cites-2014
*> rules: [GR-14.8.3.3-1]
*> portable: unverified
*>---
*> ISO/IEC 1989:2014 14.8.2.2 (the returning-items clause COBOL-2023 numbers §2023:14.8.3.3) rule 1: an object-reference
*> returning item not described ACTIVE-CLASS conforms "the same as if a SET statement were performed in the activated
*> runtime element with the returning item in the activated element as the sending operand". The standard class BASE's
*> New returns an object of the class it is invoked on (N6718A), and §2014:14.9.35.2 SR12a admits into a receiver
*> described with a class-name (N6718B) only a sender of that class or a subclass of it: N6718A is neither, so the INVOKE
*> RETURNING does not conform (§2014:14.9.22.3 GR8 places the result into identifier-4). The refusal can fail two ways:
*> not refused at all, or refused citing another edition's clause in place of §2014:14.8.2.2 (kb/Work PB6717, the
*> COBOL-2014 number of the rule; the 2002 twin is pb6717-invoke-returning-cites-2002).
IDENTIFICATION DIVISION.
CLASS-ID. N6718A INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
END OBJECT.
END CLASS N6718A.

IDENTIFICATION DIVISION.
CLASS-ID. N6718B INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
END OBJECT.
END CLASS N6718B.

IDENTIFICATION DIVISION.
PROGRAM-ID. N6718MAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS N6718A
    CLASS N6718B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 OB USAGE OBJECT REFERENCE N6718B.
PROCEDURE DIVISION.
MAIN-P.
    INVOKE N6718A "New" RETURNING OB.
    STOP RUN.
END PROGRAM N6718MAIN.
*>--- test
*> id: pb4107-invoke-returning-funcptr-same-signature
*> rules: [GR-14.8.3.3-2]
*> portable: unverified
*>---
      *> kb/Work PB4107 - the function-pointer twin of pb4107-invoke-returning-same-signature: a typed INVOKE returning a
      *> FUNCTION-POINTER TO F4107A into a receiving item TO F4107B, the two of one signature. 9.3.6 rule 6 matches
      *> (14.9.39.3 SR20: the same signature) and 14.8.3.3's "the same ... USAGE clauses" refuses the pair at compile
      *> time (14.9.23.3 SR5 c); COBOL0828).
      *> 14.8.3.3: "If the sending operand is not an object reference, the receiving operand shall have the same ALIGN,
      *>   BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses"   cite.py: OK  14.8.3.3 2)
      *> 14.9.39.3 SR20: "The function-prototypes associated with identifier-12 and identifier-13 shall have the same
      *>   signature."   cite.py: OK  14.9.39.3 20)
      *> 14.9.23.3 SR5 c): "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3, Returning items
      *>   apply."   cite.py: OK  14.9.23.3 5) c)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. F4107A IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       01 L-R PIC 9(6).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
       END FUNCTION F4107A.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. F4107B IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       01 L-S PIC 9(6).
       PROCEDURE DIVISION USING L-Y RETURNING L-S.
       END FUNCTION F4107B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T4107F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION F4107B
           CLASS C4107F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP2 USAGE FUNCTION-POINTER TO F4107B.
       01 OC USAGE OBJECT REFERENCE C4107F.
       PROCEDURE DIVISION.
           INVOKE C4107F "NEW" RETURNING OC
           INVOKE OC "RF1" RETURNING FP2
           GOBACK.
       END PROGRAM T4107F.

       IDENTIFICATION DIVISION.
       CLASS-ID. C4107F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION F4107A
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RF1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF USAGE FUNCTION-POINTER TO F4107A.
       PROCEDURE DIVISION RETURNING LF.
           SET LF TO NULL.
       END METHOD RF1.
       END OBJECT.
       END CLASS C4107F.
*>--- test
*> id: pb4107-invoke-returning-same-signature
*> rules: [GR-14.8.3.3-2]
*> portable: unverified
*>---
      *> kb/Work PB4107 - a typed INVOKE returning a pointer TO P1 into a receiving item TO P2, where P1 and P2 have one
      *> signature. 9.3.6 rule 6 sends the MATCH to SET (14.9.39.3 SR22: the same signature), so RP1 is bound; its
      *> returning item then conforms by 14.8.3.3, "the same ... USAGE clauses", and the TO phrase is compared by the
      *> prototype it names: TO P1 is not TO P2, refused at compile time (14.9.23.3 SR5 c); COBOL0828).
      *> 14.8.3.3: "If the sending operand is not an object reference, the receiving operand shall have the same ALIGN,
      *>   BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses"   cite.py: OK  14.8.3.3 2)
      *> 9.3.6 rule 6: "may be a sending item in a SET statement with the returning item as the receiving item"
      *>   cite.py: OK  9.3.6 6)
      *> 14.9.23.3 SR5 c): "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3, Returning items
      *>   apply."   cite.py: OK  14.9.23.3 5) c)
      *> The universal INVOKE of the same pair sets EC-OO-UNIVERSAL instead (14.9.23.4 GR7 c)): the positive golden
      *> _unassigned/pb2464_prototype_pointer_signature_type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4107R1 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM P4107R1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4107R2 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
       END PROGRAM P4107R2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T4107R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P4107R2
           CLASS C4107R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT2 IS TYPEDEF USAGE PROGRAM-POINTER TO P4107R2.
       01 R2 TYPE PT2.
       01 OC USAGE OBJECT REFERENCE C4107R.
       PROCEDURE DIVISION.
           INVOKE C4107R "NEW" RETURNING OC
           INVOKE OC "RP1" RETURNING R2
           GOBACK.
       END PROGRAM T4107R.

       IDENTIFICATION DIVISION.
       CLASS-ID. C4107R INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P4107R1
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PT1 IS TYPEDEF USAGE PROGRAM-POINTER TO P4107R1.
       PROCEDURE DIVISION.
       METHOD-ID. RP1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP TYPE PT1.
       PROCEDURE DIVISION RETURNING LP.
           SET LP TO NULL.
       END METHOD RP1.
       END OBJECT.
       END CLASS C4107R.
*>--- test
*> id: pb2985_active_class_returning_universal_invocation
*> rules: [GR-14.8.3.3-2, GR-14.9.23.4-7]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB2985 - an ACTIVE-CLASS returning item delivered through a UNIVERSAL invocation (a method
      *> invoked through an object reference described with no class).
      *> ISO 14.8.3.3 rule 2 (cite.py --check 14.8.3.3 -> OK 14.8.3.3 2)): "If the returning item in the activated
      *> element is described with an ACTIVE-CLASS phrase, the conformance rules are the same as the conformance
      *> rules for a SET statement specified in the activating element with the following operands: a) A receiving
      *> operand that is the returning item in the activating element. b) A sending operand that is an object
      *> reference described as follows: ... 4. If the activated method is invoked with any other object reference,
      *> the sending operand has the same description as that object reference." (OK 14.8.3.3 2) b) 4.)
      *> A universal invoking reference is "any other object reference", so the sending operand is a UNIVERSAL object
      *> reference whatever the class of the object it holds. 14.9.39.3 SR12 (OK 14.9.39.3 12)) lists the senders a
      *> receiving item described with an object-class-name takes - an object-class-name reference, an ACTIVE-CLASS
      *> reference, SELF, NULL - and SR10 and SR14 close their lists the same way, so a universal sender is valid only
      *> into a UNIVERSAL receiving item (SR8: OK 14.9.39.3 8)): a typed receiving item does not conform.
      *> 14.9.23.4 GR7 c) (OK 14.9.23.4 7)): through a universal object reference "the rules for conformance
      *> specified in 14.8.2, Parameters and 14.8.3, Returning items apply. If a violation of these rules is
      *> detected, the EC-OO-UNIVERSAL exception condition is set to exist if checking for it is enabled in both the
      *> activated method and the activating runtime element, the method invocation is not successful". The
      *> conformance is a property of the DESCRIPTIONS, not of the object returned, so it is due when the object is
      *> in fact of the receiving item's class; an invocation that is not successful leaves the receiving item
      *> unchanged.
      *> Classes: P2985P (instance method RA returns SELF, factory method FA returns a new object through SELF "NEW",
      *> both with an ACTIVE-CLASS returning item); P2985S INHERITS P2985P; Q2985 declares RA the same way in a class
      *> written with EC-OO checking OFF. The program's own checking is ON except in t10.
      *> DERIVATION (every case's receiving item starts NULL; "delivered" = not NULL afterwards):
      *>  t01 U  (a P2985S object) RA -> universal item           SR8: conforms                      delivered
      *>  t02 U  RA -> OP (P2985P)          universal sender, SR12 admits none      EC-OO-UNIVERSAL, NULL
      *>  t03 OS (typed P2985S) RA -> OP    COMPILE time, rule 2 b) 4. gives the sender OS's own description
      *>      (P2985S): SR12 a)2. a subclass of P2985P - conforms; the typed lane is unchanged   delivered
      *>  t04 UF (P2985S's factory) FA -> universal item          SR8: conforms                      delivered
      *>  t05 UF FA -> OP                   universal sender, SR12 admits none      EC-OO-UNIVERSAL, NULL
      *>  t06 UF NEW (BASE's New, 16.2: "usage object reference active-class") -> OB (BASE): the 9.3.6 rule 6 match
      *>      holds (the class containing the item is BASE, SR12 b)2.), the conformance does not   EC-OO-UNIVERSAL
      *>  t07 UF NEW -> universal item      SR8: conforms                                              delivered
      *>  t08 U  FactoryObject (16.2: "factory of active-class") -> FB (FACTORY OF BASE)  EC-OO-UNIVERSAL, NULL
      *>  t09 UQ (a Q2985 object) RA -> OQ (Q2985): a violation, but checking is enabled only in the activating
      *>      element and not in the activated method (GR7 c) "both") - no exception condition; the object is of
      *>      the receiving item's class, so the delivery narrows it                                    delivered
      *>  t10 U  RA -> OP with checking OFF in the activating element: nothing is checked, the object is a P2985S
      *>      and OP takes it                                                                        delivered
      *> A conforming case prints its tag and "delivered"; a violation prints its HANDLED= line first.
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2985M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS P2985P
           CLASS P2985S
           CLASS Q2985.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAG PIC X(3).
       01 OS  USAGE OBJECT REFERENCE P2985S.
       01 OQ  USAGE OBJECT REFERENCE Q2985.
       01 OP  USAGE OBJECT REFERENCE P2985P.
       01 OB  USAGE OBJECT REFERENCE BASE.
       01 FB  USAGE OBJECT REFERENCE FACTORY OF BASE.
       01 U   USAGE OBJECT REFERENCE.
       01 UQ  USAGE OBJECT REFERENCE.
       01 UF  USAGE OBJECT REFERENCE.
       01 U2  USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO.
       H-P.
           DISPLAY TAG " HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE P2985S "NEW" RETURNING OS
           SET U TO OS
           INVOKE Q2985 "NEW" RETURNING OQ
           SET UQ TO OQ
           SET UF TO P2985S
           MOVE "t01" TO TAG
           SET U2 TO NULL
           INVOKE U "RA" RETURNING U2
           IF U2 = NULL DISPLAY TAG " NULL" ELSE DISPLAY TAG " delivered" END-IF
           MOVE "t02" TO TAG
           SET OP TO NULL
           INVOKE U "RA" RETURNING OP
           IF OP = NULL DISPLAY TAG " NULL" ELSE DISPLAY TAG " delivered" END-IF
           MOVE "t03" TO TAG
           SET OP TO NULL
           INVOKE OS "RA" RETURNING OP
           IF OP = NULL DISPLAY TAG " NULL" ELSE DISPLAY TAG " delivered" END-IF
           MOVE "t04" TO TAG
           SET U2 TO NULL
           INVOKE UF "FA" RETURNING U2
           IF U2 = NULL DISPLAY TAG " NULL" ELSE DISPLAY TAG " delivered" END-IF
           MOVE "t05" TO TAG
           SET OP TO NULL
           INVOKE UF "FA" RETURNING OP
           IF OP = NULL DISPLAY TAG " NULL" ELSE DISPLAY TAG " delivered" END-IF
           MOVE "t06" TO TAG
           SET OB TO NULL
           INVOKE UF "NEW" RETURNING OB
           IF OB = NULL DISPLAY TAG " NULL" ELSE DISPLAY TAG " delivered" END-IF
           MOVE "t07" TO TAG
           SET U2 TO NULL
           INVOKE UF "NEW" RETURNING U2
           IF U2 = NULL DISPLAY TAG " NULL" ELSE DISPLAY TAG " delivered" END-IF
           MOVE "t08" TO TAG
           SET FB TO NULL
           INVOKE U "FactoryObject" RETURNING FB
           IF FB = NULL DISPLAY TAG " NULL" ELSE DISPLAY TAG " delivered" END-IF
           MOVE "t09" TO TAG
           SET OQ TO NULL
           INVOKE UQ "RA" RETURNING OQ
           IF OQ = NULL DISPLAY TAG " NULL" ELSE DISPLAY TAG " delivered" END-IF
           MOVE "t10" TO TAG
           SET OP TO NULL
           >>TURN EC-OO CHECKING OFF
           INVOKE U "RA" RETURNING OP
           >>TURN EC-OO CHECKING ON
           IF OP = NULL DISPLAY TAG " NULL" ELSE DISPLAY TAG " delivered" END-IF
           DISPLAY "END".
           STOP RUN.
       END PROGRAM PB2985M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P2985P INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           INVOKE SELF "NEW" RETURNING R
           GOBACK.
       END METHOD FA.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF
           GOBACK.
       END METHOD RA.
       END OBJECT.
       END CLASS P2985P.

       IDENTIFICATION DIVISION.
       CLASS-ID. P2985S INHERITS FROM P2985P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P2985P.
       END CLASS P2985S.

       >>TURN EC-OO CHECKING OFF
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2985 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF
           GOBACK.
       END METHOD RA.
       END OBJECT.
       END CLASS Q2985.
*>--- test
*> id: pb1167-returning-fixed-sender-any-length-receiver
*> rules: [GR-14.8.3.3-L3.4]
*> portable: unverified
*>---
      *> ISO 14.8.3.3 rule 4 (cite.py --check 14.8.3.3 "If the receiving operand is described with the ANY
      *> LENGTH clause, the sending operand shall also be described with the ANY LENGTH clause" -> OK 14.8.3.3
      *> 4)): rule 5 relaxes the length of an ANY LENGTH SENDER only; a RETURNING item delivered to an ANY
      *> LENGTH RECEIVER (here the caller's formal AL) from a FIXED-length sending item is a non-conforming
      *> pair.  PB1167 makes the conforming pairings reachable and keeps this prohibition: GETFIX returns
      *> PIC X(5) and AL is ANY LENGTH.  COBOL0828.  kb/Work PB1167.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1167N3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1167N3C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE PB1167N3C.
       01 A5  PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1167N3C "NEW" RETURNING OBJ.
           CALL "CALLER" AS NESTED USING A5.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O2 USAGE OBJECT REFERENCE PB1167N3C.
       LINKAGE SECTION.
       01 AL PIC X ANY LENGTH.
       PROCEDURE DIVISION USING AL.
           INVOKE PB1167N3C "NEW" RETURNING O2.
           INVOKE O2 "GETFIX" RETURNING AL.
           GOBACK.
       END PROGRAM CALLER.
       END PROGRAM PB1167N3.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1167N3C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETFIX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(5).
       PROCEDURE DIVISION RETURNING R.
       MAIN.
           MOVE "AB" TO R.
       END METHOD GETFIX.
       END OBJECT.
       END CLASS PB1167N3C.
