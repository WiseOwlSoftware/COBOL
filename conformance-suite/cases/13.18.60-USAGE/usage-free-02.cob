*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb389-interface-name-with-only
*> rules: [GR-13.18.60.4-22]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.2: the USAGE OBJECT REFERENCE general format stacks THREE alternatives
      *> in one bracket pair — interface-name-1 alone, [FACTORY OF] ACTIVE-CLASS, and
      *> [FACTORY OF] object-class-name-1 [ONLY].  ONLY belongs to the THIRD alternative and
      *> to no other, and §2023:13.18.60.4 GR22c states the interface reading with no subordinate
      *> rules at all ("If interface-name-1 is specified, the object referenced by this data
      *> item shall implement interface-1") while the ONLY reading, GR22 d)2., is stated only
      *> for an object-class-name.  The grammar cannot tell an interface-name from an
      *> object-class-name — both are one user-defined word — so it parses the superset and
      *> the binder makes this rejection once the name resolves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB389N3I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB389N3I ONLY.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB389N3.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB389N3I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE PB389N3I.
*>--- test
*> id: pb496_object_reference_storage
*> rules: [GR-13.18.60.4-22, DOC-A.1-214]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.4 GR22a — "The amount of storage allocated for an object reference
      *> data item is implementor-defined and is not necessarily the same for every object
      *> reference."  Annex A.1 item 214 makes that amount REQUIRED user documentation, and
      *> WiseOwl COBOL's determination is docs/CONFORMANCE.md item DOC-A.1-214: an object
      *> reference IS one .NET managed reference, so every shape of the §2023:13.18.60.2 general
      *> format allocates the SAME amount — the runtime's reference width, 8 bytes on the
      *> 64-bit runtime this compiler targets.  This golden is that determination's witness.
      *> kb/Work PB496.
      *>
      *> §2023:15.14.3 argument rule 1 admits the measurement: "Argument-1 shall be an alphanumeric
      *> or national literal, a based entry, a type-name, or a data item of any class or
      *> category" — an object reference is a data item of class object (GR22), so
      *> FUNCTION BYTE-LENGTH is defined on one, and §2023:15.14.4 RV1 makes its returned value
      *> "the length of argument-1 in number of bytes": exactly the GR22 a) amount.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE DETERMINATION — NOT FROM A RUN:
      *>   U=00008   the universal object reference (GR22 b))
      *>   T=00008   an object-class-name reference (GR22 d)1.b.)
      *>   O=00008   the same with the ONLY phrase (GR22 d)2.b.)
      *>   F=00008   a FACTORY OF reference (GR22 d)1.a.)
      *>   I=00008   an interface-name reference (GR22 c))
      *> DISCRIMINATOR: GR22 a) expressly permits these to DIFFER, so five equal numbers is a
      *> determination and not a tautology — an implementation carrying a fat pointer for the
      *> universal shape and a thin one for the typed shapes conforms too, and answers
      *> differently here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB496S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB496SI
           CLASS PB496SC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 T USAGE OBJECT REFERENCE PB496SC.
       01 O USAGE OBJECT REFERENCE PB496SC ONLY.
       01 F USAGE OBJECT REFERENCE FACTORY OF PB496SC.
       01 I USAGE OBJECT REFERENCE PB496SI.
       01 N PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION BYTE-LENGTH(U) TO N.
           DISPLAY "U=" N.
           MOVE FUNCTION BYTE-LENGTH(T) TO N.
           DISPLAY "T=" N.
           MOVE FUNCTION BYTE-LENGTH(O) TO N.
           DISPLAY "O=" N.
           MOVE FUNCTION BYTE-LENGTH(F) TO N.
           DISPLAY "F=" N.
           MOVE FUNCTION BYTE-LENGTH(I) TO N.
           DISPLAY "I=" N.
           GOBACK.
       END PROGRAM PB496S.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB496SI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE PB496SI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB496SC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB496SI.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS PB496SI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD PING.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB496SI.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD PING.
       END OBJECT.
       END CLASS PB496SC.
*>--- test
*> id: pb451_set_format5_class_name_sender
*> rules: [GR-13.18.60.4-22, SR-14.9.39.3-11, SR-14.9.39.3-13, GR-14.9.39.4-10]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 / §2023:14.9.39.4 — SET format 5 with object-class-name-1 as the SENDER.
      *> The sender is a class NAME, not identifier-4, and §2023:14.9.39.4 GR10 says what it sends:
      *> "If object-class-name-1 is specified, a reference to the factory object of the class
      *> identified by object-class-name-1 is placed into each data item referenced by
      *> identifier-3 in the order specified."  WHICH SYNTAX RULE THEN GOVERNS IS READ OFF THE
      *> RECEIVER: SR11 when identifier-3 is described with an interface-name, SR13 when it is
      *> described with an object-class-name.  kb/Work PB451 + PB496.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES — NOT FROM A RUN:
      *>
      *> 1. SET IR TO PB451B — SR11: "If object-class-name-1 is specified and the data item
      *>    referenced by identifier-3 is described with an interface-name that identifies the
      *>    interface int-1, the factory object of object-class-name-1 shall be described with
      *>    an IMPLEMENTS clause that references int-1."  PB451B's FACTORY carries
      *>    IMPLEMENTS PB451I, so the assignment is legal, and GR10 puts PB451B's FACTORY
      *>    OBJECT — not an instance — into IR.  §2023:9.3.6 gives a class two separate method
      *>    interfaces, so INVOKE IR "PING" resolves on the FACTORY roster:   PING-B
      *>    DISCRIMINATOR: resolving the INSTANCE roster would print IPING-B.
      *>
      *> 2. SET IR TO PB451D — the same rule over the INHERITED leg.  PB451D's FACTORY carries
      *>    NO IMPLEMENTS clause of its own; §2023:11.4.4 GR2c makes its factory object implement
      *>    PB451I anyway ("the class containing the factory object inherits a class whose
      *>    factory object implements int-1"), which is the relation §2023:11.4.4 GR1 says the
      *>    IMPLEMENTS clause names ("the interfaces that are implemented … according to
      *>    9.3.11").  PB451D's FACTORY overrides PING, so the line is:                PING-D
      *>    DISCRIMINATOR: reading SR11 as a literal claim about the clause TEXT would refuse
      *>    this program outright; copying the base's factory object would print PING-B.
      *>
      *> 3. SET FO TO PB451B — SR13's leading requirement, "the data item shall be described
      *>    with the FACTORY phrase" (FO is), and SR13 a): "if the data item referenced by
      *>    identifier-3 is described with the ONLY phrase, object-class-name-1 shall be the
      *>    object-class-name specified in the description of the data item referenced by
      *>    identifier-3."  FO is described FACTORY OF PB451B ONLY and the sender names
      *>    PB451B exactly, so it holds what §2023:13.18.60.4 GR22d.2.a. allows an ONLY factory
      *>    reference to hold — "the factory object of the specified class", that class and no
      *>    subclass.  INVOKE FO "TAG" is therefore:                                  FTAG-B
      *>    DISCRIMINATOR: the same receiver with PB451D as the sender is refused — fixture
      *>    conformance:cases/13.18.60-USAGE/pb451-classname-sender-only-receiver-subclass.
      *>
      *> 4. SET F1 F2 TO PB451D — GR10's multi-receiver form, "placed into EACH data item
      *>    referenced by identifier-3 in the order specified", over receivers described
      *>    FACTORY OF PB451B WITHOUT the ONLY phrase, which §2023:13.18.60.4 GR22d.1.a. lets hold
      *>    "the factory object of the specified class OR OF A SUBCLASS".  SR13 b) permits the
      *>    subclass name.  Both receivers answer TAG with PB451D's override:
      *>                                                                       FTAG-D  FTAG-D
      *>    DISCRIMINATOR: placing the reference into only the first receiver leaves F2 null
      *>    and raises EC-OO-NULL; ignoring the subclass would print FTAG-B twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB451I
           CLASS PB451B
           CLASS PB451D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IR USAGE OBJECT REFERENCE PB451I.
       01 FO USAGE OBJECT REFERENCE FACTORY OF PB451B ONLY.
       01 F1 USAGE OBJECT REFERENCE FACTORY OF PB451B.
       01 F2 USAGE OBJECT REFERENCE FACTORY OF PB451B.
       PROCEDURE DIVISION.
       MAIN.
           SET IR TO PB451B.
           INVOKE IR "PING".
           SET IR TO PB451D.
           INVOKE IR "PING".
           SET FO TO PB451B.
           INVOKE FO "TAG".
           SET F1 F2 TO PB451D.
           INVOKE F1 "TAG".
           INVOKE F2 "TAG".
           GOBACK.
       END PROGRAM PB451M.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB451I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE PB451I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB451I.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS PB451I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING-B".
       END METHOD PING.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-B".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IPING-B".
       END METHOD PING.
       END OBJECT.
       END CLASS PB451B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451D INHERITS FROM PB451B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451B
           INTERFACE PB451I.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. PING OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING-D".
       END METHOD PING.
       METHOD-ID. TAG OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-D".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PING OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IPING-D".
       END METHOD PING.
       END OBJECT.
       END CLASS PB451D.
*>--- test
*> id: pb389-only-receiver-subclass-sender
*> rules: [GR-13.18.60.4-22, SR-14.9.39.3-12]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 12 a)1.: "if the data item referenced by identifier-3 is
      *> described with an ONLY phrase, the data item referenced by identifier-4 shall be
      *> described with the ONLY phrase, and the object-class-name specified in the
      *> description of the data item referenced by identifier-4 shall be the same as the
      *> object-class-name specified in the description of the data item referenced by
      *> identifier-3."  §2023:13.18.60.4 GR22d.2.b. is the reason: an ONLY reference "shall
      *> contain … an instance object of the specified class", never a subclass instance —
      *> so the SUBCLASS assignment a)2. permits without ONLY is exactly what a)1. forbids
      *> with it.  The permitted twin (the same SET without ONLY) runs in
      *> conformance-suite/cases/14.9.39-SET/l1_set_sr12a2_class_conformance.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N4B
           CLASS PB389N4D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BO USAGE OBJECT REFERENCE PB389N4B ONLY.
       01 D  USAGE OBJECT REFERENCE PB389N4D.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB389N4D "NEW" RETURNING D.
           SET BO TO D.
           STOP RUN.
       END PROGRAM PB389N4.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N4B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB389N4B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N4D INHERITS FROM PB389N4B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB389N4B.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB389N4D.
*>--- test
*> id: pb451-classname-sender-only-receiver-subclass
*> rules: [GR-13.18.60.4-22, SR-14.9.39.3-13]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 13 a): "if the data item referenced by identifier-3 is
      *> described with the ONLY phrase, object-class-name-1 shall be the object-class-name
      *> specified in the description of the data item referenced by identifier-3."
      *> §2023:13.18.60.4 GR22d.2.a. is why: with ONLY, "the object referenced by this data item
      *> shall be the factory object of the specified class" — that class exactly, where
      *> d)1.a. (no ONLY) admits "or of a subclass".  The receiver here is FACTORY OF …C ONLY
      *> and the sender names …D, a subclass.  The twin WITHOUT the ONLY phrase is the
      *> `SET F1 F2 TO PB451D` line of conformance:cases/13.18.60-USAGE/pb451_set_format5_class_name_sender,
      *> which is legal and prints FTAG-D — so the ONLY axis is what decides, not the names.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N2C
           CLASS PB451N2D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE OBJECT REFERENCE FACTORY OF PB451N2C ONLY.
       PROCEDURE DIVISION.
       MAIN.
           SET F TO PB451N2D.
           STOP RUN.
       END PROGRAM PB451N2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N2C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-C".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB451N2C.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N2D INHERITS FROM PB451N2C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N2C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-D".
       END METHOD TAG.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB451N2D.
*>--- test
*> id: pb451-active-class-factory-receiver-in-instance-method
*> rules: [GR-13.18.60.4-22, SR-14.9.39.3-14]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 14 b)2.: with identifier-3 described with an ACTIVE-CLASS
      *> phrase and the sender "the predefined object SELF", "if the data item referenced by
      *> identifier-3 is described with a FACTORY phrase, the method containing the SET
      *> statement shall be defined in the factory definition of its containing class."
      *> §2023:13.18.60.4 GR22e.1.: with FACTORY the item shall hold "the factory object of that
      *> class", and SELF in an instance method is an instance object.  The conforming twin is
      *> the FMK method of conformance:cases/9.3.6-Method-invocation/pb389_object_reference_descriptor (SET FA TO SELF
      *> inside a FACTORY method, prints PING-D).

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N8.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N8C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB451N8C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451N8C "NEW" RETURNING O.
           INVOKE O "MK".
           STOP RUN.
       END PROGRAM PB451N8.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N8C INHERITS FROM BASE.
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
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
       END METHOD MK.
       END OBJECT.
       END CLASS PB451N8C.
*>--- test
*> id: pb451-active-class-receiver-in-factory-method
*> rules: [GR-13.18.60.4-22, SR-14.9.39.3-14]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 14 b)1.: with identifier-3 described with an ACTIVE-CLASS
      *> phrase and the sender "the predefined object SELF", "if the data item referenced by
      *> identifier-3 is described without a FACTORY phrase, the method containing the SET
      *> statement shall be defined in the instance definition of its containing class."
      *> §2023:13.18.60.4 GR22e.2. is the semantics being protected: without FACTORY the item
      *> shall hold "an instance object of that class", and SELF in a factory method is not
      *> one.  ⛔ SR14 b)1. is WORD FOR WORD SR12 c)3. — `cite.py --check` on the sentence
      *> returns rule 12, never 14 — which is precisely why the compiler runs ONE placement
      *> predicate over the receiver's FACTORY axis and lets the receiver's KIND choose the
      *> clause it names.  The conforming twin is the MK method of
      *> conformance:cases/9.3.6-Method-invocation/pb389_object_reference_descriptor (SET A TO SELF, prints DERIVED).

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB451N7.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB451N7C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB451N7C "MK".
           STOP RUN.
       END PROGRAM PB451N7.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB451N7C.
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
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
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
       END CLASS PB451N7C.
*>--- test
*> id: pb548-set-restricted-into-unrestricted
*> rules: [GR-13.18.60.4-23, SR-14.9.39.3-19]
*> portable: unverified
*>---
      *> kb/Work PB548 - the CONVERSE direction over the same third arm of SET Format 7: `SET R TO P`
      *> with a plain pointer-item sender (setToValueStatement -> SetPointerBinder.BindSetPointer). P is
      *> restricted to type TT; R is an unrestricted USAGE POINTER.
      *> ISO 14.9.39.3 SR19, its unnumbered continuation paragraph: "If identifier-6 references a
      *> restricted data-pointer, either identifier-5 shall reference a data-pointer restricted to the
      *> same type or data-name-1 shall be a typed item of the type to which identifier-6 is restricted."
      *> (python scripts/spec/cite.py --check 14.9.39.3 "If identifier-6 references a restricted
      *> data-pointer, either identifier-5 shall reference a data-pointer restricted to the same type"
      *> -> OK 14.9.39.3 19))
      *> The SAME statement written with an ADDRESS OF receiver beside it was already refused
      *> (negative/pb450-set-format7-restricted-sender-second-receiver); this plain spelling was not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB548NEG2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT IS TYPEDEF STRONG.
          05 F1 PIC X(4).
       01 PT IS TYPEDEF USAGE POINTER TO TT.
       01 V TYPE TT.
       01 P TYPE PT.
       01 R USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ADDRESS OF V
           SET R TO P
           STOP RUN.
*>--- test
*> id: pb548-set-unrestricted-into-restricted
*> rules: [GR-13.18.60.4-23, SR-14.9.39.3-19]
*> portable: unverified
*>---
      *> kb/Work PB548 - THE THIRD ARM of SET Format 7. `SET P TO R`, a plain pointer-item sender, reaches
      *> the binder through setToValueStatement (SetPointerBinder.BindSetPointer), not setAddressStatement
      *> (PtrBinder.BindSetAddress), and it used to check only the operands' CATEGORY: the unrestricted
      *> address in R was stored into the restricted P, and `SET ADDRESS OF L TO P` then described the
      *> first four characters of the PIC X(8) item C as type TT.
      *> ISO 14.9.39.3 SR19: "If identifier-5 references a restricted data-pointer, identifier-6 shall be
      *> the predefined address NULL or shall reference a data-pointer restricted to the same type."
      *> (python scripts/spec/cite.py --check 14.9.39.3 "If identifier-5 references a restricted
      *> data-pointer, identifier-6 shall be the predefined address NULL or shall reference a data-pointer
      *> restricted to the same type" -> OK 14.9.39.3 19))
      *> The rule it protects, 13.18.60.4 GR23: "A restricted data-pointer shall contain only the
      *> predefined address NULL or the address of a data item of the specified type." (cite.py --check
      *> 13.18.60.4 -> OK 23)). R is USAGE POINTER with no TO phrase - unrestricted - so it is neither.
      *> Below 2002 the whole family draws the TYPEDEF introduction gate instead, hence reject-at 2002 up.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB548NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT IS TYPEDEF STRONG.
          05 F1 PIC X(4).
       01 PT IS TYPEDEF USAGE POINTER TO TT.
       01 P TYPE PT.
       01 R USAGE POINTER.
       01 C PIC X(8) VALUE "12345678".
       01 L TYPE TT BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           SET R TO ADDRESS OF C
           SET P TO R
           SET ADDRESS OF L TO P
           DISPLAY "L=[" F1 OF L "]"
           STOP RUN.
*>--- test
*> id: pb548_set_restricted_pointer_plain
*> rules: [GR-13.18.60.4-23, SR-14.9.39.3-19]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB548 - the CONFORMING face of the third SET Format 7 arm: a plain pointer-item sender
      *> (`SET P2 TO P1`, setToValueStatement -> SetPointerBinder.BindSetPointer) between two data-pointers
      *> restricted to the SAME type, and a TO NULL sender, both of which ISO 14.9.39.3 SR19 admits:
      *> "If identifier-5 references a restricted data-pointer, identifier-6 shall be the predefined
      *> address NULL or shall reference a data-pointer restricted to the same type."
      *> (python scripts/spec/cite.py --check 14.9.39.3 "If identifier-5 references a restricted
      *> data-pointer, identifier-6 shall be the predefined address NULL or shall reference a data-pointer
      *> restricted to the same type" -> OK 14.9.39.3 19))
      *> EXPECTED, from the rules:
      *>  . 14.9.39.4 GR12 - "the address identified by identifier-6 is stored in each data item
      *>    referenced by identifier-5" - so after SET P2 P3 TO P1 both hold ADDRESS OF V1, and the based
      *>    item L rebased through P3 reads V1's content: L=[ABCD].
      *>  . SET P1 TO NULL stores the predefined address NULL (GR12 again), so P1 = NULL is true: P1-NULL.
      *>  . P2 is untouched by the SET of P1, so L rebased through P2 still reads V1: L2=[ABCD].
      *> The unrestricted-into-restricted and restricted-into-unrestricted spellings of the same arm are
      *> the negatives pb548-set-unrestricted-into-restricted / pb548-set-restricted-into-unrestricted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB548POS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT IS TYPEDEF STRONG.
          05 F1 PIC X(4).
       01 PT IS TYPEDEF USAGE POINTER TO TT.
       01 V1 TYPE TT.
       01 P1 TYPE PT.
       01 P2 TYPE PT.
       01 P3 TYPE PT.
       01 L TYPE TT BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABCD" TO F1 OF V1
           SET P1 TO ADDRESS OF V1
           SET P2 P3 TO P1
           SET ADDRESS OF L TO P3
           DISPLAY "L=[" F1 OF L "]"
           SET P1 TO NULL
           IF P1 = NULL
               DISPLAY "P1-NULL"
           ELSE
               DISPLAY "P1-NOT-NULL"
           END-IF
           SET ADDRESS OF L TO P2
           DISPLAY "L2=[" F1 OF L "]"
           GOBACK.
END PROGRAM PB548POS.
*>--- test
*> id: pb549-program-address-below-2002
*> rules: [GR-13.18.60.4-24]
*> portable: unverified
*>---
      *> kb/Work PB549 — the BELOW-INTRODUCTION half. §2023:14.9.39.2 Format 9 (program-pointer-assignment) and the
      *> §2023:8.4.3.13 program-address-identifier that fills it are the COBOL-2002 program-pointer family: §2023:8.5.2.9
      *> category program-pointer, §2023:13.18.60.4 GR24's USAGE PROGRAM-POINTER item and PROGRAM-POINTER's own
      *> §2023:8.9 reservation all arrive together at 2002. So at --std 85 this program names its edition
      *> (COBOL0900, constructs.json set-program-pointer-2002 beside usage-program-pointer-2002) rather
      *> than drawing the bare `COBOL0001: cannot parse construct near 'PROGRAM'` it drew at EVERY edition
      *> before the general format had a grammar rule at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB549B85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PP USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN.
           SET PP TO ADDRESS OF PROGRAM "PB549NS"
           STOP RUN.
*>--- test
*> id: pb817-set-program-pointer-signature
*> rules: [GR-13.18.60.4-25, SR-14.9.39.3-22]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.39.3 SR22 - "If identifier-7 references a restricted program-pointer, identifier-8
*> shall be the predefined address NULL or shall reference a program-pointer and the program-prototypes
*> associated with identifier-7 and identifier-8 shall have the same signature." PPU is an UNRESTRICTED
*> program-pointer: it is associated with no program-prototype at all, so no same-signature reading can be
*> satisfied. (14.8.2.3.2 states the same requirement explicitly in the argument-passing direction: "if
*> either is a restricted pointer, both shall be restricted and of the same type.") COBOL1959 - the one
*> code SR20 and SR22 share, because they are one rule over two carriers. kb/Work PB817.
*> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
*> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
*> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
*> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPPTGT IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 L-X PIC 9(4).
PROCEDURE DIVISION USING L-X.
END PROGRAM NEGPPTGT.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPP06.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM NEGPPTGT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO NEGPPTGT.
01 PPR TYPE PPT.
01 PPU USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN.
    SET PPR TO PPU
    STOP RUN.
END PROGRAM NEGPP06.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPPTGT.
DATA DIVISION.
LINKAGE SECTION.
01 L-X PIC 9(4).
PROCEDURE DIVISION USING L-X.
    GOBACK.
END PROGRAM NEGPPTGT.
