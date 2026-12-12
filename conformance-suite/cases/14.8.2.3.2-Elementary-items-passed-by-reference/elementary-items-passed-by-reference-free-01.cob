*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1115-function-arg-universal-mismatch
*> rules: [GR-14.8.2.3.2-1]
*> portable: unverified
*>---
      *> kb/Work PB1115 - ISO 14.8.2.3.2 rule 1: "If either the argument or
      *> the formal parameter is a universal object reference, the
      *> corresponding formal parameter or argument shall be a universal
      *> object reference." 8.4.3.2.3 SR13 imports it into a function
      *> activation. The formal is universal and W-O is described with a
      *> class-name -> COBOL2470. (Before the fix it compiled and
      *> failed only at run time through the .NET carrier.)
      *> cite.py --check 14.8.2.3.2 "If either the argument or the formal
      *>   parameter is a universal object reference" -> OK  14.8.2.3.2 1)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. N1115UF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS N1115UC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-O USAGE OBJECT REFERENCE.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING L-O RETURNING L-R.
           IF L-O = NULL MOVE "NULL" TO L-R ELSE MOVE "OBJ " TO L-R
           END-IF
           GOBACK.
       END FUNCTION N1115UF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1115UM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION N1115UF
           CLASS N1115UC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-O USAGE OBJECT REFERENCE N1115UC.
       01 WR PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION N1115UF(W-O) TO WR
           DISPLAY "R=" WR
           STOP RUN.
       END PROGRAM N1115UM.

       IDENTIFICATION DIVISION.
       CLASS-ID. N1115UC.
       IDENTIFICATION DIVISION.
       FACTORY.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       END OBJECT.
       END CLASS N1115UC.
*>--- test
*> id: pb1115-function-arg-interface-mismatch
*> rules: [GR-14.8.2.3.2-2]
*> portable: unverified
*>---
      *> kb/Work PB1115 - ISO 14.8.2.3.2 rule 2: "If either the argument or
      *> the formal parameter is described with an interface-name, the
      *> corresponding formal parameter or argument shall be described
      *> with the same interface-name." 8.4.3.2.3 SR13 imports it into a
      *> function activation. The formal names interface N1115II and
      *> W-O names class N1115IC (which implements it) -> COBOL2470.
      *> cite.py --check 14.8.2.3.2 "described with an interface-name, the
      *>   corresponding formal parameter or argument shall be described
      *>   with the same interface-name" -> OK  14.8.2.3.2 2)
       IDENTIFICATION DIVISION.
       FUNCTION-ID. N1115IF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE N1115II.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-O USAGE OBJECT REFERENCE N1115II.
       01 L-R PIC X(4).
       PROCEDURE DIVISION USING L-O RETURNING L-R.
           IF L-O = NULL MOVE "NULL" TO L-R ELSE MOVE "OBJ " TO L-R
           END-IF
           GOBACK.
       END FUNCTION N1115IF.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1115IM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION N1115IF
           CLASS N1115IC
           INTERFACE N1115II.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-O USAGE OBJECT REFERENCE N1115IC.
       01 WR PIC X(4).
       PROCEDURE DIVISION.
           MOVE FUNCTION N1115IF(W-O) TO WR
           DISPLAY "R=" WR
           STOP RUN.
       END PROGRAM N1115IM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. N1115II.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE N1115II.

       IDENTIFICATION DIVISION.
       CLASS-ID. N1115IC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE N1115II.
       IDENTIFICATION DIVISION.
       FACTORY.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS N1115II.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END OBJECT.
       END CLASS N1115IC.
*>--- test
*> id: message-tag-call-argument-mismatch
*> rules: [GR-14.8.2.3.2-4]
*> accept: [2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB4740 review R1-5 - D-MCS-ARG (docs/CONFORMANCE.md): a message-tag argument conforms to a message-tag
      *> formal and to no other class. 14.8.2.3.2 rule 4 sends the pair that names a message tag to the rules the standard
      *> leaves empty (cite.py --check 14.8.2.3.2 OK, rule 4), so the implementation applies the pointer rule; 14.9.4.4 GR3
      *> d) makes the violation EC-PROGRAM-ARG-MISMATCH: "If a violation of these rules is detected, the
      *> EC-PROGRAM-ARG-MISMATCH exception condition is set to exist if checking for it is enabled in both the activated
      *> program and activating runtime element, the program call is not successful" (cite.py --check 14.9.4.4 OK, GR 3 d)).
      *> The >>TURN below covers both units. The first CALL passes a tag to the tag formal and succeeds; the second passes a
      *> numeric item to it, so the ON EXCEPTION phrase runs (GR3 h) 1) and the callee's statements never do.
      *> Derived: NOT-EXC, then MISMATCH-CAUGHT.
      >>TURN EC-PROGRAM-ARG-MISMATCH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTARGMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-T USAGE MESSAGE-TAG.
       01 W-N PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "MTARGSUB" USING W-T
               ON EXCEPTION DISPLAY "MISMATCH-CAUGHT"
               NOT ON EXCEPTION DISPLAY "NOT-EXC"
           END-CALL
           CALL "MTARGSUB" USING W-N
               ON EXCEPTION DISPLAY "MISMATCH-CAUGHT"
               NOT ON EXCEPTION DISPLAY "NOT-EXC"
           END-CALL
           STOP RUN.
       END PROGRAM MTARGMAIN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTARGSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION USING L-T.
       MAIN-PARA.
           GOBACK.
       END PROGRAM MTARGSUB.
*>--- test
*> id: message-tag-refused-call-prototype-argument
*> rules: [GR-14.8.2.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-5 - D-MCS-ARG (docs/CONFORMANCE.md): a message-tag formal accepts a message-tag argument and
      *> no other class. Where a program prototype makes the pairing checkable at compile time, 14.8.2.3.2 rule 4 (cite.py
      *> --check 14.8.2.3.2 OK, rule 4) leaves a message tag the rules of no other class, so the implementation applies the
      *> pointer rule and the CALL of the prototype with a numeric argument is COBOL1688 (the call-argument-conformance
      *> diagnostic its pointer twin pb1063-restricted-pointer-call-by-content draws). The run-time twin is
      *> message-tag-call-argument-mismatch.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTPROTO IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION USING L-T.
       END PROGRAM MTPROTO.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTPMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM MTPROTO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL MTPROTO USING W-N
           STOP RUN.
       END PROGRAM MTPMAIN.
*>--- test
*> id: pb1112-active-class-ref-invocation
*> rules: [GR-14.8.2.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB1112 -- ISO 14.8.2.3.2 rule 4: an ACTIVE-CLASS formal
      *> passed BY REFERENCE takes a) an ACTIVE-CLASS argument only when
      *> "the method to be activated shall be invoked with the predefined
      *> object references SELF or SUPER, or with an object reference
      *> described with the ACTIVE-CLASS phrase", or b) an argument
      *> "described with an object-class-name and the ONLY phrase" when it
      *> is invoked with that class-name or an ONLY reference to it. Here N
      *> invokes M through O2, described C1 WITHOUT ONLY, with the
      *> ACTIVE-CLASS argument Y: neither alternative holds -- COBOL0828.
      *> (Before the fix the invocation was never consulted and this ran.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB12R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C12R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C12R.
       PROCEDURE DIVISION.
           INVOKE C12R "NEW" RETURNING O
           INVOKE O "N"
           STOP RUN.
       END PROGRAM PB12R.
       IDENTIFICATION DIVISION.
       CLASS-ID. C12R INHERITS FROM BASE.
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
       01 LK USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING LK.
           DISPLAY "IN-M".
       END METHOD M.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 Y USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 O2 USAGE OBJECT REFERENCE C12R.
       PROCEDURE DIVISION.
           SET Y TO SELF
           SET O2 TO SELF
           INVOKE O2 "M" USING BY REFERENCE Y.
       END METHOD N.
       END OBJECT.
       END CLASS C12R.
*>--- test
*> id: pb4107-call-byref-pointer-two-types
*> rules: [GR-14.8.2.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB4107 - a restricted program-pointer passed BY REFERENCE needs a formal OF THE SAME TYPE, and two
      *> type-names that restrict alike are two types.
      *> 14.8.2.3.2: "If either is a restricted pointer, both shall be restricted and of the same type."
      *>   cite.py: OK  14.8.2.3.2 4)
      *> 8.5.3.1: "Two typed items are of the same type when:" "The items are described with TYPE clauses that reference
      *>   equivalent type declarations"   cite.py: OK  8.5.3.1 - and equivalent declarations have the same type-name.
      *> 14.9.4.3 SR25: "The rules for conformance specified in 14.8.2, Parameters and 14.8.3, Returning items apply."
      *>   cite.py: OK  14.9.4.3 25)
      *> S4107N is specified earlier in the group, so its formal is known at compile time (12.3.8.4 GR10 a)) and the CALL
      *> is refused there: PC is of type TC, the formal F of type TB, both TO P4107N (COBOL1688). A SET PB TO PC, or the
      *> same CALL BY CONTENT, is legal (14.9.39.3 SR22, one prototype): the positive golden
      *> pb4107_restricted_pointer_identity_and_signature.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4107N IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM P4107N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4107N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P4107N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB TYPEDEF USAGE PROGRAM-POINTER TO P4107N.
       LINKAGE SECTION.
       01 F TYPE TB.
       PROCEDURE DIVISION USING F.
           GOBACK.
       END PROGRAM S4107N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T4107N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P4107N
           PROGRAM S4107N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TC TYPEDEF USAGE PROGRAM-POINTER TO P4107N.
       01 PC TYPE TC.
       PROCEDURE DIVISION.
           SET PC TO NULL
           CALL S4107N USING BY REFERENCE PC
           GOBACK.
       END PROGRAM T4107N.
*>--- test
*> id: pb4107-invoke-byref-datapointer-two-types
*> rules: [GR-14.8.2.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB4107 - the data-pointer twin: PA is of type TA and the method's formal LP of type TB, both USAGE
      *> POINTER TO G. 9.3.6 3 e) matches (one USAGE clause) and binds M; its 14.8.2.3.2 conformance, which a typed
      *> INVOKE asks at compile time (14.9.23.3 SR5 c)), refuses the pair (COBOL0828).
      *> 14.8.2.3.2: "If either is a restricted pointer, both shall be restricted and of the same type."
      *>   cite.py: OK  14.8.2.3.2 4)
      *> 8.5.3.1: "Two typed items are of the same type when:" "The items are described with TYPE clauses that reference
      *>   equivalent type declarations"   cite.py: OK  8.5.3.1
      *> 14.9.23.3 SR5 c): "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3, Returning items
      *>   apply."   cite.py: OK  14.9.23.3 5) c)
      *> A SET PB TO PA is legal: 14.9.39.3 SR19 asks only "a data-pointer restricted to the same type" (G), which a BY
      *> CONTENT pass asks too (14.8.2.3.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T4107D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C4107D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G TYPEDEF PIC X(4).
       01 TA TYPEDEF USAGE POINTER TO G.
       01 PA TYPE TA.
       01 OC USAGE OBJECT REFERENCE C4107D.
       PROCEDURE DIVISION.
           INVOKE C4107D "NEW" RETURNING OC
           INVOKE OC "M" USING BY REFERENCE PA
           GOBACK.
       END PROGRAM T4107D.

       IDENTIFICATION DIVISION.
       CLASS-ID. C4107D INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G TYPEDEF PIC X(4).
       01 TB TYPEDEF USAGE POINTER TO G.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP TYPE TB.
       PROCEDURE DIVISION USING BY REFERENCE LP.
           DISPLAY "in M".
       END METHOD M.
       END OBJECT.
       END CLASS C4107D.
*>--- test
*> id: pb1112_active_class_invocation
*> rules: [GR-14.8.2.3.2-4, GR-14.8.2.3.3-1, GR-14.8.2.3.3-2, GR-14.8.3.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1112 -- an ACTIVE-CLASS formal parameter or returning
      *> item conforms against HOW THE METHOD IS INVOKED.
      *> ISO 14.8.2.3.2 rule 4 (BY REFERENCE): the argument shall be
      *>  a) "an object reference described with the ACTIVE-CLASS phrase
      *>     ... and the method to be activated shall be invoked with the
      *>     predefined object references SELF or SUPER, or with an object
      *>     reference described with the ACTIVE-CLASS phrase", or
      *>  b) "an object reference described with an object-class-name and
      *>     the ONLY phrase ... and the method to be activated shall be
      *>     invoked with that object-class-name or with an object
      *>     reference described with that object-class-name and the ONLY
      *>     phrase".
      *> ISO 14.8.2.3.3 states the BY CONTENT twin as the same two
      *> invocation conditions plus a SET (1: into an ACTIVE-CLASS
      *> receiver, 2: into "that object-class-name and the ONLY phrase").
      *> ISO 14.8.3.3 rule 2 b): an ACTIVE-CLASS returning item sends
      *> "that same object-class-name and an ONLY phrase" when invoked
      *> through it (1.), "an ACTIVE-CLASS phrase" through SELF (2.), and
      *> the reference's own description otherwise (4.).
      *> DERIVATION of the output. PB12A invokes M on X (described C1
      *> ONLY) with X itself BY REFERENCE and BY CONTENT -- alternative b)
      *> / 2): M displays its counter, M#1 and M#2. MR through X returns
      *> a C1 ONLY sender (rule 2 b) 1.-4.), which SET SR12 a)1. admits
      *> into Y (C1 ONLY): Y and X reference the same object, SAME. N runs
      *> in the object: SELF-invoked M with an ACTIVE-CLASS argument BY
      *> REFERENCE, BY CONTENT and SELF itself (alternative a) / 1)) gives
      *> M#3 M#4 M#5, and MR through SELF sends ACTIVE-CLASS into the
      *> ACTIVE-CLASS Z (SR14 a)), which is then that object: N-SAME.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB12A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C12A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE C12A ONLY.
       01 Y USAGE OBJECT REFERENCE C12A ONLY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE C12A "NEW" RETURNING X
           INVOKE X "M" USING BY REFERENCE X
           INVOKE X "M" USING BY CONTENT X
           INVOKE X "MR" RETURNING Y
           IF Y = X
               DISPLAY "SAME"
           ELSE
               DISPLAY "DIFFERENT"
           END-IF
           INVOKE X "N"
           GOBACK.
       END PROGRAM PB12A.
       IDENTIFICATION DIVISION.
       CLASS-ID. C12A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING LK.
           ADD 1 TO CNT
           DISPLAY "M#" CNT.
       END METHOD M.
       METHOD-ID. MR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD MR.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 Z USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 W USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
           SET W TO SELF
           INVOKE SELF "M" USING BY REFERENCE W
           INVOKE SELF "M" USING BY CONTENT W
           INVOKE SELF "M" USING SELF
           INVOKE SELF "MR" RETURNING Z
           IF Z = W
               DISPLAY "N-SAME"
           ELSE
               DISPLAY "N-DIFFERENT"
           END-IF.
       END METHOD N.
       END OBJECT.
       END CLASS C12A.
*>--- test
*> id: pb4107_restricted_pointer_identity_and_signature
*> rules: [GR-14.8.2.3.2-4, GR-14.8.2.3.3-2, SR-14.9.39.3-22]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB4107 - two relations over restricted program-pointers, each where the standard asks it.
      *> 14.8.2.3.2: "If either is a restricted pointer, both shall be restricted and of the same type."
      *>   cite.py: OK  14.8.2.3.2 4)
      *> 8.5.3.1: "Two typed items are of the same type when:" "The items are described with TYPE clauses that reference
      *>   equivalent type declarations"   cite.py: OK  8.5.3.1 - equivalence needs "the same type-name" and "the same ...
      *>   USAGE clauses", and the USAGE clause's TO phrase names a prototype.
      *> 13.18.60.3 SR19: "If program-prototype-name-1 is specified, the TYPEDEF clause shall be specified for the subject
      *>   of the entry."   cite.py: OK  13.18.60.3 19) - so every restricted program-pointer is a typed item.
      *> 14.8.2.3.3: "the conformance rules shall be the same as if a SET statement were performed"
      *>   cite.py: OK  14.8.2.3.3 2)
      *> 14.9.39.3 SR22: "the program-prototypes associated with identifier-7 and identifier-8 shall have the same
      *>   signature"   cite.py: OK  14.9.39.3 22)
      *> 9.3.6 3 e): "the corresponding parameter has the same ALIGNED, ANY LENGTH, BLANK WHEN ZERO, DYNAMIC LENGTH,
      *>   JUSTIFIED, PICTURE, SIGN, and USAGE clauses"   cite.py: OK  9.3.6 3) e)
      *> 14.9.4.4 GR3 d): "If a violation of these rules is detected, the EC-PROGRAM-ARG-MISMATCH exception condition is
      *>   set to exist"   cite.py: OK  14.9.4.4 3) d)
      *> 14.9.23.4 GR7 c): "the EC-OO-UNIVERSAL exception condition is set to exist"   cite.py: OK  14.9.23.4 7)
      *> P4107A and P4107B are two prototypes of one signature (USING 9(4)). TA restricts to P4107A; TB and TC restrict
      *> alike to P4107B under two type-names. S4107 (defined after the caller, its details the program prototype
      *> definition ahead of every unit, so 12.3.8.4 GR10 b) applies - cite.py: OK  12.3.8.4 10) b)) and the method M take
      *> a formal of type TB. The CALL of S4107 is checked against the prototype at compile time (and, since the program
      *> is the prototype's, at the activation too), so the BY REFERENCE CALLs of PA (TO P4107A is not TO P4107B) and
      *> of PC (type TC is not type TB) are compile-time refusals, witnessed by pb4107-call-byref-pointer-two-types
      *> (kb/Work PB2103: S4107 used to FOLLOW the caller with no prototype, which 12.3.8.3 SR14 does not admit).
      *> DERIVATION:
      *>   SET PB TO PA, SET PC TO PB - SR22: one signature, legal: "set ok".
      *>   CALL BY REFERENCE PB - the same type (TB) and USAGE clause (TO P4107B): "in sub", "ref same ok".
      *>   CALL BY CONTENT PA - 14.8.2.3.3 sends it to SR22, one signature: "in sub", "content ok".
      *>   INVOKE U "M" USING PB - 9.3.6 3 e) matches and 14.8.2.3.2 conforms: "in M".
      *>   INVOKE U "M" USING PC - 3 e) matches (one USAGE clause), so M is bound, and 14.8.2.3.2 then refuses the two
      *>     types under GR7 c): HANDLED=EC-OO-UNIVERSAL, M does not run.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4107A IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM P4107A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4107B IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-Y PIC 9(4).
       PROCEDURE DIVISION USING L-Y.
       END PROGRAM P4107B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4107 IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P4107B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TB TYPEDEF USAGE PROGRAM-POINTER TO P4107B.
       01 F TYPE TB.
       PROCEDURE DIVISION USING F.
       END PROGRAM S4107.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T4107.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P4107A
           PROGRAM P4107B
           PROGRAM S4107
           CLASS C4107.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TA TYPEDEF USAGE PROGRAM-POINTER TO P4107A.
       01 TB TYPEDEF USAGE PROGRAM-POINTER TO P4107B.
       01 TC TYPEDEF USAGE PROGRAM-POINTER TO P4107B.
       01 PA TYPE TA.
       01 PB TYPE TB.
       01 PC TYPE TC.
       01 U USAGE OBJECT REFERENCE.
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
           SET PA TO NULL
           SET PB TO PA
           SET PC TO PB
           DISPLAY "set ok"
           CALL S4107 USING BY REFERENCE PB
               ON EXCEPTION DISPLAY "ref same exc " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "ref same ok"
           END-CALL
           CALL S4107 USING BY CONTENT PA
               ON EXCEPTION DISPLAY "content exc " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION DISPLAY "content ok"
           END-CALL
           INVOKE C4107 "NEW" RETURNING U
           INVOKE U "M" USING PB
           INVOKE U "M" USING PC
           DISPLAY "done"
           GOBACK.
       END PROGRAM T4107.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4107.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P4107B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB TYPEDEF USAGE PROGRAM-POINTER TO P4107B.
       LINKAGE SECTION.
       01 F TYPE TB.
       PROCEDURE DIVISION USING F.
           DISPLAY "in sub"
           GOBACK.
       END PROGRAM S4107.

       IDENTIFICATION DIVISION.
       CLASS-ID. C4107 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM P4107B
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB TYPEDEF USAGE PROGRAM-POINTER TO P4107B.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP TYPE TB.
       PROCEDURE DIVISION USING BY REFERENCE LP.
           DISPLAY "in M".
       END METHOD M.
       END OBJECT.
       END CLASS C4107.
*>--- test
*> id: pb2985_active_class_formal_universal_invocation
*> rules: [GR-14.8.2.3.2-4, GR-14.9.23.4-7]
*> accept: [2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB2985 (review finding R1-2: the formal half of the returning-item rule) - an ACTIVE-CLASS FORMAL
      *> parameter handed an argument through a UNIVERSAL invocation (a method invoked through an object reference
      *> described with no class).
      *> ISO 14.8.2.3.2 rule 4 (cite.py --check 14.8.2.3.2 -> OK 14.8.2.3.2 4)): "If the formal parameter is described
      *> with the ACTIVE-CLASS phrase, one of the following conditions shall be true: a) The argument shall be an
      *> object reference described with the ACTIVE-CLASS phrase, ... and the method to be activated shall be invoked
      *> with the predefined object references SELF or SUPER, or with an object reference described with the
      *> ACTIVE-CLASS phrase. b) The argument shall be an object reference described with an object-class-name and
      *> the ONLY phrase, ... and the method to be activated shall be invoked with that object-class-name or with an
      *> object reference described with that object-class-name and the ONLY phrase." A universal invoking reference
      *> is none of SELF, SUPER, an ACTIVE-CLASS reference, an object-class-name or an ONLY reference, so no argument
      *> conforms, whatever class the object holds. Every argument of a universal INVOKE is BY REFERENCE (14.9.23.3 SR6),
      *> so 14.8.2.3.3's BY CONTENT paragraph (the same two invocations) is not reached.
      *> 14.9.23.4 GR7 c) (OK 14.9.23.4 7)): through a universal object reference "the rules for conformance specified
      *> in 14.8.2, Parameters ... apply. If a violation of these rules is detected, the EC-OO-UNIVERSAL exception
      *> condition is set to exist if checking for it is enabled in both the activated method and the activating
      *> runtime element, the method invocation is not successful". 9.3.6 binds the method first (7 b): a method whose
      *> match fails ends in EC-OO-METHOD, never in EC-OO-UNIVERSAL.
      *> Classes: P2985F (BASE) declares FA (ACTIVE-CLASS formal), FF (FACTORY OF ACTIVE-CLASS formal), FO (OPTIONAL
      *> ACTIVE-CLASS formal) and FN (a universal formal); Q2985F is written with EC-OO checking OFF and declares FA;
      *> G2985 is an unrelated class. The program's own checking is ON except in t06.
      *> DERIVATION (every method that runs displays its own tag):
      *>  t01 U (a P2985F) FA USING U       match 3 d) 4. holds (an object of the class the method runs on); GR7 c) rule 4
      *>      is violated                                                         EC-OO-UNIVERSAL, FA does not run
      *>  t02 U FF USING FC (P2985F's factory object, from FactoryObject)  match 3 d) 5. holds; rule 4 is violated
      *>                                                                          EC-OO-UNIVERSAL, FF does not run
      *>  t03 U FN USING U                   a universal formal takes a universal argument (14.8.2.3.2 rule 1); no ACTIVE-CLASS
      *>      formal                                                              FN-RAN
      *>  t04 U FO USING OMITTED             an OMITTED argument has no description to conform (9.3.6 3 b))   FO-RAN
      *>  t05 U FO USING U                   an OPTIONAL ACTIVE-CLASS formal handed an argument is rule 4 too  EC-OO-UNIVERSAL
      *>  t06 U FA USING U, EC-OO checking OFF in the activating element: nothing is checked                   FA-RAN
      *>  t07 UQ (a Q2985F) FA USING UQ      a violation, but checking is enabled only in the activating element and not in
      *>      the activated method (GR7 c) "both")                                 FA-RAN (Q's)
      *>  t08 U FA USING UG (a G2985)        9.3.6 3 d) 4.: not an object of the class the method runs on, so the method does
      *>      not match and no method is bound                                    EC-OO-METHOD, not EC-OO-UNIVERSAL
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2985F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P2985F
           CLASS Q2985F
           CLASS G2985.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAG PIC X(3).
       01 U   USAGE OBJECT REFERENCE.
       01 UQ  USAGE OBJECT REFERENCE.
       01 UG  USAGE OBJECT REFERENCE.
       01 FC  USAGE OBJECT REFERENCE.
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
           INVOKE P2985F "NEW" RETURNING U
           INVOKE Q2985F "NEW" RETURNING UQ
           INVOKE G2985 "NEW" RETURNING UG
           INVOKE U "FactoryObject" RETURNING FC
           MOVE "t01" TO TAG
           INVOKE U "FA" USING U
           MOVE "t02" TO TAG
           INVOKE U "FF" USING FC
           MOVE "t03" TO TAG
           INVOKE U "FN" USING U
           MOVE "t04" TO TAG
           INVOKE U "FO" USING OMITTED
           MOVE "t05" TO TAG
           INVOKE U "FO" USING U
           MOVE "t06" TO TAG
           >>TURN EC-OO CHECKING OFF
           INVOKE U "FA" USING U
           >>TURN EC-OO CHECKING ON
           MOVE "t07" TO TAG
           INVOKE UQ "FA" USING UQ
           MOVE "t08" TO TAG
           INVOKE U "FA" USING UG
           DISPLAY "END".
           STOP RUN.
       END PROGRAM PB2985F.

       IDENTIFICATION DIVISION.
       CLASS-ID. P2985F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. FA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING LA.
           DISPLAY "FA-RAN".
       END METHOD FA.
       METHOD-ID. FF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION USING LF.
           DISPLAY "FF-RAN".
       END METHOD FF.
       METHOD-ID. FO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LO USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING OPTIONAL LO.
           DISPLAY "FO-RAN".
       END METHOD FO.
       METHOD-ID. FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING LN.
           DISPLAY "FN-RAN".
       END METHOD FN.
       END OBJECT.
       END CLASS P2985F.

       >>TURN EC-OO CHECKING OFF
       IDENTIFICATION DIVISION.
       CLASS-ID. Q2985F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. FA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING LA.
           DISPLAY "FA-RAN-Q".
       END METHOD FA.
       END OBJECT.
       END CLASS Q2985F.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2985 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS G2985.
*>--- test
*> id: message-tag-call-by-reference
*> rules: [GR-14.8.2.3.2-4, SR-14.2.2-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag as an argument (ISO 14.8.2.3.2, D-MCS-ARG in docs/CONFORMANCE.md).
      *> 14.8.2.3.2 rule 4: "If neither the formal parameter nor the argument is of class message-tag, object, or
      *> pointer, the conformance rules are the following:" (cite.py --check 14.8.2.3.2 OK, rule 4) - the rules for the
      *> other classes do not apply to a message tag, and the standard states none of its own; the implementation
      *> applies the pointer rule (a message-tag argument for a message-tag formal). BY REFERENCE passes the item and
      *> the activated program sees and changes the same tag (14.9.4.4 GR3); BY CONTENT passes a copy. Here the
      *> activated program sees the null content both ways (L-T = NULL) and SETs its formal to NULL.
      *> 14.2.2 SR2 admits a message tag as a BY VALUE formal: "Each data-name-1 specified in a BY VALUE phrase shall be
      *> defined as a data item of class numeric, message-tag, object, or pointer." (cite.py --check 14.2.2 OK, SR 2.)
      *> BYVAL below is that header; it compiles and is not activated (a CALL BY VALUE message-tag argument is refused
      *> by 14.9.4.3 SR22, which does not name the class).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAGCALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 USAGE MESSAGE-TAG.
       01 N PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN.
           CALL "MSGTAGSUB" USING T1 N
           IF T1 = NULL
              DISPLAY "CALLER SEES NULL"
           END-IF
           CALL "MSGTAGSUB" USING BY CONTENT T1 BY CONTENT N
           GOBACK.
       END PROGRAM MSGTAGCALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAGSUB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-T USAGE MESSAGE-TAG.
       01 L-N PIC 9(4).
       PROCEDURE DIVISION USING L-T L-N.
       MAIN.
           IF L-T = NULL
              DISPLAY "CALLEE SEES NULL " L-N
           END-IF
           SET L-T TO NULL
           GOBACK.
       END PROGRAM MSGTAGSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MSGTAGBYVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-T USAGE MESSAGE-TAG.
       PROCEDURE DIVISION USING BY VALUE L-T.
       MAIN.
           GOBACK.
       END PROGRAM MSGTAGBYVAL.
