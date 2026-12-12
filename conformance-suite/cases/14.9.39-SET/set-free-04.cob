*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb929-set-sr10-class-sender-not-implementing
*> rules: [SR-14.9.39.3-10]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 10 b) 2.: for an interface-name receiver, a sender described with an
      *> object-class-name and WITHOUT a FACTORY phrase is permitted only if "the objects of the specified class shall
      *> implement int-1".  OX is described with the class P9B2C, whose instance definition carries no IMPLEMENTS
      *> clause, so SET RI TO OX (RI described with the interface P9B2I) violates SR10 b) 2. and shall be refused.
      *> The conforming twin is conformance:cases/9.3.6-Method-invocation/pb389_object_reference_descriptor (SET R TO B).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9B2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P9B2C
           INTERFACE P9B2I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RI USAGE OBJECT REFERENCE P9B2I.
       01 OX USAGE OBJECT REFERENCE P9B2C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P9B2C "NEW" RETURNING OX.
           SET RI TO OX.
           STOP RUN.
       END PROGRAM P9B2.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9B2I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE P9B2I.

       IDENTIFICATION DIVISION.
       CLASS-ID. P9B2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS P9B2C.
*>--- test
*> id: pb929-set-sr10-factory-sender-not-implementing
*> rules: [SR-14.9.39.3-10]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 10 b) 1.: for an interface-name receiver, a sender described with an
      *> object-class-name and WITH a FACTORY phrase is permitted only if "the factory object of the specified class shall
      *> implement int-1".  FF is described FACTORY OF P9B1C.  P9B1C's INSTANCE definition carries IMPLEMENTS P9B1I and
      *> its FACTORY definition carries none, so SET RI TO FF violates SR10 b) 1. and shall be refused.
      *> DISCRIMINATOR: the instance half implements the interface and the factory half does not, so a check that asked
      *> the instance-side relation (SR10 b) 2.'s question) for a FACTORY sender would accept this program.  The
      *> conforming twin is conformance:cases/9.3.6-Method-invocation/pb389_object_reference_descriptor (SET R TO F).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9B1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P9B1C
           INTERFACE P9B1I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RI USAGE OBJECT REFERENCE P9B1I.
       01 FF USAGE OBJECT REFERENCE FACTORY OF P9B1C.
       PROCEDURE DIVISION.
       MAIN.
           SET FF TO P9B1C.
           SET RI TO FF.
           STOP RUN.
       END PROGRAM P9B1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9B1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE P9B1I.

       IDENTIFICATION DIVISION.
       CLASS-ID. P9B1C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE P9B1I.
       IDENTIFICATION DIVISION.
       FACTORY.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS P9B1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING".
       END METHOD PING.
       END OBJECT.
       END CLASS P9B1C.
*>--- test
*> id: pb929-set-sr10-interface-sender-unrelated
*> rules: [SR-14.9.39.3-10]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 10 a): when the receiver (identifier-3) is described with an interface-name that
      *> identifies the interface int-1, the data item referenced by identifier-4 shall be "an object reference described
      *> with an interface-name that identifies int-1 or an interface inheriting from int-1".  RI is described with the
      *> interface P9A1I; RZ is described with the interface P9A1Z, which neither is P9A1I nor INHERITS FROM it, so
      *> SET RI TO RZ violates SR10 a) and shall be refused.
      *> DISCRIMINATOR: the conforming twin is conformance:cases/14.9.39-SET/pb929_set_sr10_interface_receiver_senders,
      *> whose sender interface INHERITS FROM the receiver's; the two differ only by that INHERITS FROM clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9A1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE P9A1I
           INTERFACE P9A1Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RI USAGE OBJECT REFERENCE P9A1I.
       01 RZ USAGE OBJECT REFERENCE P9A1Z.
       PROCEDURE DIVISION.
       MAIN.
           SET RI TO RZ.
           STOP RUN.
       END PROGRAM P9A1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9A1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE P9A1I.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P9A1Z.
       PROCEDURE DIVISION.
       METHOD-ID. ZING.
       PROCEDURE DIVISION.
       END METHOD ZING.
       END INTERFACE P9A1Z.
*>--- test
*> id: pb929_set_sr10_interface_receiver_senders
*> rules: [SR-14.9.39.3-10]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 10 — the closed list of senders (identifier-4) a SET format 5 admits into a
      *> receiver (identifier-3) described with an interface-name that identifies the interface int-1.  kb/Work PB929.
      *> This program is the positive witness of the two alternatives no other golden writes into an
      *> interface-named receiver (the others are witnessed by pb389_object_reference_descriptor, a b) 1./2. and
      *> c) 1./2. witness, and by oo_set_self_interface and pb451_set_format5_self_sender, a d) 1./2. witness).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES — NOT FROM A RUN:
      *>
      *> 1. SET RJ TO OC: RJ is described with the interface PB929J, OC with the class PB929C and no FACTORY
      *>    phrase, so SR10 b) 2. ("the objects of the specified class shall implement int-1", here int-1 is
      *>    PB929J) is satisfied by PB929C's OBJECT IMPLEMENTS PB929J.
      *>
      *> 2. SET RI TO RJ is SR10 a): RI is described with the interface PB929I, and the sender RJ "is an object
      *>    reference described with an interface-name that identifies int-1 or an interface inheriting from
      *>    int-1" — PB929J INHERITS FROM PB929I, so the second alternative holds.  INVOKE RI "PING" resolves
      *>    on the object RJ holds, a PB929C instance, so PB929C's PING runs:                            PING-C
      *>    DISCRIMINATOR: a check that tested only for the identical interface (a direct match) refuses line 2.
      *>
      *> 3. SET RI TO NULL is SR10 e) ("the predefined object reference NULL").  §2023:13.18.60.4 GR22 makes null a
      *>    legal content of every object reference, so the assignment is unconditional.  The IF then observes
      *>    it, true when RI references no object:                                                     NULLOK
      *>    DISCRIMINATOR: the line runs after RI has held a real PB929C object, so it proves the SET cleared it.
      *>
      *> The refusing arms are fixtures, one rule alternative each, each differing from a conforming program by
      *> the one clause SR10 names:
      *> conformance:cases/14.9.39-SET/pb929-set-sr10-interface-sender-unrelated (a),
      *> …-class-sender-not-implementing (b) 2.), …-factory-sender-not-implementing (b) 1.),
      *> …-active-class-sender-not-implementing (c) 2.).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB929A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB929C
           INTERFACE PB929I
           INTERFACE PB929J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC USAGE OBJECT REFERENCE PB929C.
       01 RJ USAGE OBJECT REFERENCE PB929J.
       01 RI USAGE OBJECT REFERENCE PB929I.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB929C "NEW" RETURNING OC.
           SET RJ TO OC.
           SET RI TO RJ.
           INVOKE RI "PING".
           SET RI TO NULL.
           IF RI = NULL
               DISPLAY "NULLOK"
           END-IF.
           GOBACK.
       END PROGRAM PB929A.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB929I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE PB929I.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB929J INHERITS FROM PB929I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB929I.
       PROCEDURE DIVISION.
       END INTERFACE PB929J.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB929C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB929J.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB929J.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING-C".
       END METHOD PING.
       END OBJECT.
       END CLASS PB929C.
*>--- test
*> id: pb451-classname-sender-factory-not-implements
*> rules: [SR-14.9.39.3-11]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 11: "If object-class-name-1 is specified and the data item
      *> referenced by identifier-3 is described with an interface-name that identifies the
      *> interface int-1, the factory object of object-class-name-1 shall be described with an
      *> IMPLEMENTS clause that references int-1."  §2023:14.9.39.4 GR10 makes the class NAME send
      *> the class's FACTORY object, so it is the FACTORY definition that has to implement the
      *> interface.  Here the INSTANCE definition does and the FACTORY definition does not —
      *> the discriminator, because a screen that asked the instance-side closure (or asked
      *> merely "is the receiver typed at all") would accept this program.
      *> The conforming twin is conformance:cases/13.18.60-USAGE/pb451_set_format5_class_name_sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB451N1I
           CLASS PB451N1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB451N1I.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO PB451N1C.
           STOP RUN.
       END PROGRAM PB451N1.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB451N1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE PB451N1I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N1C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB451N1I.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB451N1I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IPING".
       END METHOD PING.
       END OBJECT.
       END CLASS PB451N1C.
*>--- test
*> id: l1_set_sr12c2_self_conformance
*> rules: [SR-14.9.39.3-12]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 SR12c.2. — SET format 5 with the predefined
      *> object reference SELF as identifier-4 and an
      *> object-class-name receiver: "the class containing the SET
      *> statement shall be the same class or a subclass of the class
      *> specified in the description of the data item referenced by
      *> identifier-3".
      *> Neither receiver carries ONLY, so c)1. is satisfied; both
      *> SETs sit in an INSTANCE method and neither receiver carries
      *> FACTORY, so c)3. is satisfied and c)4. does not apply.  The
      *> only rule under test is therefore c)2., and BOTH of the
      *> classes it admits are exercised:
      *>   SET R  TO SELF in L1C2B, R  described OBJECT REFERENCE
      *>     L1C2B  — the SAME-CLASS leg.
      *>   SET R-DERIVED TO SELF in L1C2D, R-DERIVED described OBJECT REFERENCE
      *>     L1C2B, L1C2D INHERITS FROM L1C2B — the SUBCLASS leg.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULE TEXT AND ITS
      *> NEIGHBOURS.  §2023:8.4.3.8.4 GR1: "SELF and SUPER both reference
      *> the object that was used to invoke the method in which the
      *> reference to SELF or SUPER appears."  §2023:14.9.39.4 GR9: a
      *> reference to the object identified by identifier-4 is placed
      *> into the data item referenced by identifier-3.  §2023:14.9.23.4
      *> GR2: the invoked method is a method OF THAT OBJECT.  So
      *> INVOKE O "GRAB" runs in an L1C2B object and prints BASE, and
      *> INVOKE P "GRABD" runs in an L1C2D object whose SPEAK is the
      *> OVERRIDE and prints DERIVED — even though R-DERIVED's declared
      *> class is the base class L1C2B.
      *> DISCRIMINATOR: resolving SPEAK on R-DERIVED's DECLARED class, or
      *> copying only the base part of the object across the widening,
      *> would print BASE twice; only the subclass leg's line moves.
      *>
      *> The REJECTING twin is negative/l1-set-sr12c2-self-narrowing,
      *> where the SET sits in the BASE class and the receiver is
      *> described with the SUBCLASS — the direction c)2. forbids.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SETC2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C2B
           CLASS L1C2D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE L1C2B.
       01 P USAGE OBJECT REFERENCE L1C2D.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1C2B "NEW" RETURNING O.
           INVOKE O "GRAB".
           INVOKE L1C2D "NEW" RETURNING P.
           INVOKE P "GRABD".
           GOBACK.
       END PROGRAM L1SETC2.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C2B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS L1C2B.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE L1C2B.
       PROCEDURE DIVISION.
       METHOD-ID. GRAB.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
           INVOKE R "SPEAK".
       END METHOD GRAB.

       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BASE".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1C2B.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C2D INHERITS FROM L1C2B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C2B.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R-DERIVED USAGE OBJECT REFERENCE L1C2B.
       PROCEDURE DIVISION.
       METHOD-ID. GRABD.
       PROCEDURE DIVISION.
       MAIN.
           SET R-DERIVED TO SELF.
           INVOKE R-DERIVED "SPEAK".
       END METHOD GRABD.

       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DERIVED".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1C2D.
*>--- test
*> id: pb389-active-class-factory-presence
*> rules: [SR-14.9.39.3-12]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 12 b)3.: with an ACTIVE-CLASS sender into a receiver
      *> described with an object-class-name, "the presence or absence of the FACTORY phrase
      *> shall be the same as in the description of the data item referenced by
      *> identifier-3."  The receiver here is described FACTORY OF and so holds a class's
      *> FACTORY object (§2023:13.18.60.4 GR22d.1.a.); the ACTIVE-CLASS sender carries no FACTORY
      *> phrase and so holds an INSTANCE object (GR22 e)2.).  The axis is invariant in both
      *> directions — the twin without ACTIVE-CLASS is pb389-factory-presence-mismatch.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N7.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB389N7.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N7C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 RCVF USAGE OBJECT REFERENCE FACTORY OF PB389N7C.
       01 A  USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       MAIN.
           SET A TO SELF.
           SET RCVF TO A.
       END METHOD MK.
       END OBJECT.
       END CLASS PB389N7C.
*>--- test
*> id: pb389-factory-presence-mismatch
*> rules: [SR-14.9.39.3-12]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 12 a)3.: "the presence or absence of the FACTORY phrase
      *> shall be the same as in the description of the data item referenced by
      *> identifier-3."  A FACTORY-described reference holds a class's FACTORY object
      *> (§2023:13.18.60.4 GR22d.1.a.) and one described without it holds an INSTANCE object
      *> (d)1.b.) — two different objects of two different method interfaces (§2023:9.3.6), so the
      *> axis is INVARIANT in both directions, never widening.  Until kb/Work PB389 the
      *> compiler carried no FACTORY field to compare: the rule was "enforced" only by the
      *> FACTORY OF description being refused outright.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N5C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF PB389N5C.
       01 I USAGE OBJECT REFERENCE PB389N5C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB389N5C "NEW" RETURNING I.
           SET F TO I.
           STOP RUN.
       END PROGRAM PB389N5.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N5C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB389N5C.
*>--- test
*> id: pb389-only-receiver-active-class-sender
*> rules: [SR-14.9.39.3-12]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 12 b)1.: with identifier-3 described with an
      *> object-class-name and identifier-4 "an object reference described with an
      *> ACTIVE-CLASS phrase", "the data item referenced by identifier-3 shall not be
      *> described with the ONLY phrase."  §2023:13.18.60.4 GR22e is why: an ACTIVE-CLASS
      *> reference holds an object "of the same class as the object that was used to invoke
      *> the method", which may be a SUBCLASS of the containing class, and GR22 d)2.b. lets
      *> an ONLY receiver hold only an instance of the named class exactly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N6.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB389N6.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N6C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 CO USAGE OBJECT REFERENCE PB389N6C ONLY.
       01 A  USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       MAIN.
           SET A TO SELF.
           SET CO TO A.
       END METHOD MK.
       END OBJECT.
       END CLASS PB389N6C.
*>--- test
*> id: pb451-active-class-sender-unrelated-class-receiver
*> rules: [SR-14.9.39.3-12]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 12 b)2.: with identifier-3 described with an
      *> object-class-name and identifier-4 "an object reference described with an ACTIVE-CLASS
      *> phrase", "the class containing the data item referenced by identifier-4 shall be the
      *> same class or a subclass of the class specified in the description of the data item
      *> referenced by identifier-3."  §2023:13.18.60.4 GR22e is why: an ACTIVE-CLASS reference
      *> holds an object of the class that INVOKED the method, which is the containing class
      *> or a subclass of it — so if the containing class is not the receiver's class or a
      *> subclass, no invocation can make the contents conform.
      *> b)1. and b)3., its siblings, are pinned by conformance:negative/
      *> pb389-only-receiver-active-class-sender and …/pb389-active-class-factory-presence;
      *> the CONFORMING direction of b)2. is the `SET B3 TO A` line of
      *> conformance:cases/9.3.6-Method-invocation/pb389_object_reference_descriptor.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451NA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451NAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB451NAC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451NAC "NEW" RETURNING O.
           INVOKE O "MK".
           STOP RUN.
       END PROGRAM PB451NA.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451NAU.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB451NAU.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451NAC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB451NAU.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 R USAGE OBJECT REFERENCE PB451NAU.
       PROCEDURE DIVISION.
       MAIN.
           SET A TO SELF.
           SET R TO A.
       END METHOD MK.
       END OBJECT.
       END CLASS PB451NAC.
*>--- test
*> id: pb451-self-sender-factory-method-instance-receiver
*> rules: [SR-14.9.39.3-12]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 12 c)3.: "if the data item referenced by identifier-3 is
      *> described without a FACTORY phrase, the method containing the SET statement shall be
      *> defined in the instance definition of its containing class."  Inside a FACTORY method
      *> SELF is the class's FACTORY object, and a receiver described with a bare
      *> object-class-name holds an INSTANCE object (§2023:13.18.60.4 GR22d.1.b.).  SR12 c)2. is
      *> deliberately SATISFIED here — the containing class IS the receiver's class — so the
      *> class-relation test cannot be what rejects it.
      *> This is the arm that used to escape the binder entirely and die in the BACKEND with a
      *> Roslyn CS0030 naming a synthesized type that appears nowhere in the program
      *> (kb/Work PB451); its interface twin, SR10 d), had been repaired one arm over.
      *> The conforming pair is the FMK / MK methods of
      *> conformance:cases/11.4-FACTORY/pb451_set_format5_self_sender.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N5C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451N5C "MK".
           STOP RUN.
       END PROGRAM PB451N5.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N5C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG".
       END METHOD TAG.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB451N5C.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD MK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WHO".
       END METHOD WHO.
       END OBJECT.
       END CLASS PB451N5C.
*>--- test
*> id: pb451-self-sender-instance-method-factory-receiver
*> rules: [SR-14.9.39.3-12]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 12 c)4.: "if the data item referenced by identifier-3 is
      *> described with a FACTORY phrase, the method containing the SET statement shall be
      *> defined in the factory definition of its containing class."  The mirror of c)3. and
      *> the reason both are ONE predicate: inside an INSTANCE method SELF is an instance
      *> object, and a FACTORY-described receiver holds the class's factory object
      *> (§2023:13.18.60.4 GR22d.1.a.) — two different objects of two different method interfaces
      *> (§2023:9.3.6).  Until the FACTORY axis could be DECLARED (kb/Work PB389) this rule had no
      *> writable subject at all.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N6C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB451N6C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451N6C "NEW" RETURNING O.
           INVOKE O "MK".
           STOP RUN.
       END PROGRAM PB451N6.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N6C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WHO".
       END METHOD WHO.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF PB451N6C.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD MK.
       END OBJECT.
       END CLASS PB451N6C.
