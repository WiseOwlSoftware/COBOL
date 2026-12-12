*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb389_object_reference_descriptor
*> rules: [GR-9.3.6-1, GR-9.3.6-L2.2, SR-13.18.60.3-16, GR-13.18.60.4-22, SR-14.9.39.3-10, SR-14.9.39.3-12, SR-14.9.39.3-13, SR-14.9.39.3-14, GR-14.9.39.4-9, GR-14.9.39.4-10]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60.2 — the USAGE OBJECT REFERENCE general format is a TUPLE over four
      *> INDEPENDENT axes: kind (universal | interface-name-1 | [FACTORY OF] ACTIVE-CLASS |
      *> [FACTORY OF] object-class-name-1 [ONLY]) × FACTORY × ONLY × the name.  This program
      *> writes FOUR of those shapes and exercises the §2023:14.9.39.3 SET format-5 rules that
      *> DISCRIMINATE on the axes a single class-name could not express.  kb/Work PB389.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE RULES — NOT FROM A RUN:
      *>
      *> 1. INVOKE PB389B "NEW" RETURNING B-ONLY.  §2023:16.2.1.2 GR1: "The New method allocates
      *>    storage for an object … and returns a reference to the created object" — an
      *>    INSTANCE object of exactly PB389B.  The receiver is described ONLY, and
      *>    §2023:13.18.60.4 GR22d.2.b. makes that "an instance object of the specified class";
      *>    the delivery follows the SET rules (§2023:14.8.3.3 rule 1) and satisfies §2023:14.9.39.3
      *>    SR12 a)1.  INVOKE B-ONLY "WHO" then resolves on the OBJECT (§2023:14.9.23.4 GR2 —
      *>    "identifier-1 identifies an instance object … a method OF THAT OBJECT"), so the
      *>    line is  BASE.
      *>
      *> 2. SET B TO D — SR12 a)2., the subclass leg (neither side carries ONLY or FACTORY,
      *>    so a)1. and a)3. are satisfied by absence).  INVOKE B "MK" runs PB389B's MK on a
      *>    PB389D object.  MK's LOCAL-STORAGE item is described ACTIVE-CLASS, which
      *>    §2023:13.18.60.4 GR22e binds to "the same class as the object that was used to
      *>    invoke the method in which this data description entry is specified" — PB389D.
      *>    SET A TO SELF is SR14 b)1. (no FACTORY phrase, an instance definition), and
      *>    INVOKE A "WHO" again resolves on the object, so the line is  DERIVED.
      *>    DISCRIMINATOR: an ACTIVE-CLASS item bound statically to its CONTAINING class
      *>    would print BASE here.
      *>
      *> 3. SET F TO PB389D — SR13: identifier-3 is described with an object-class-name, so
      *>    "the data item shall be described with the FACTORY phrase" (it is), and b)
      *>    "object-class-name-1 shall reference the same class or a subclass" (PB389D is a
      *>    subclass of PB389B).  F now holds PB389D's FACTORY object, which GR22 d)1.a.
      *>    expressly permits ("the factory object of the specified class or of a subclass").
      *>    INVOKE F "TAG" resolves the FACTORY method interface — §2023:9.3.6 gives a class two
      *>    separate interfaces — so the line is  FTAG-D.
      *>    DISCRIMINATOR: resolving the INSTANCE roster would not find TAG at all; copying
      *>    the base's factory object would print FTAG-B.
      *>
      *> 3b. SET B B2 TO D is the MULTI-RECEIVER form §2023:14.9.39.4 GR9 states: "a reference to
      *>    the object identified by identifier-4 is placed into EACH data item referenced by
      *>    identifier-3 in the order specified".  Both receivers then answer WHO with the
      *>    class of the object D holds — DERIVED twice.  DISCRIMINATOR: placing the
      *>    reference into only the first receiver leaves B2 null and raises EC-OO-NULL.
      *>
      *> 3c. Inside MK, SET B3 TO A is SR12 b): identifier-3 is described with an
      *>    object-class-name and identifier-4 with an ACTIVE-CLASS phrase, so b)1. (the
      *>    receiver carries no ONLY phrase), b)2. ("the class containing the data item
      *>    referenced by identifier-4 shall be the same class or a subclass" — A is written
      *>    in PB389B and the receiver is PB389B) and b)3. (neither carries FACTORY) all
      *>    hold.  SET IR TO A is SR10 c)2.: an interface-name receiver with an ACTIVE-CLASS
      *>    sender that carries no FACTORY phrase, so "the objects of the class containing
      *>    the data item referenced by identifier-4 shall implement int-1" — PB389B's
      *>    instance definition carries IMPLEMENTS PB389I.  INVOKE IR "PING" dispatches on
      *>    the object held, a PB389D instance, so the line is  IPING-D.
      *>
      *> 3d. The factory method FMK is the FACTORY-side twin: FA is described FACTORY OF
      *>    ACTIVE-CLASS, SET FA TO SELF is SR14 b)2. (the receiver carries FACTORY, and the
      *>    method IS in the factory definition), and SET FIR TO FA is SR10 c)1. — an
      *>    ACTIVE-CLASS sender WITH a FACTORY phrase, so "the factory object of the class
      *>    containing the data item referenced by identifier-4 shall implement int-1", which
      *>    PB389B's FACTORY IMPLEMENTS clause supplies.  Invoked on PB389D, the factory
      *>    object held is PB389D's, so the line is  PING-D.
      *>
      *> 3e. SET R TO B is SR10 b)2. — an interface-name receiver taking an object reference
      *>    described with an object-class-name and WITHOUT a FACTORY phrase, so "the objects
      *>    of the specified class shall implement int-1": PB389B's instance definition
      *>    carries IMPLEMENTS PB389I.  B holds the PB389D instance, so INVOKE R "PING"
      *>    prints  IPING-D.
      *>
      *> 4. SET R TO F — SR10 b)1.: the receiver is described with an interface-name, the
      *>    sender with an object-class-name AND a FACTORY phrase, so "the factory object of
      *>    the specified class shall implement int-1".  PB389B's FACTORY carries
      *>    IMPLEMENTS PB389I, so it does.  INVOKE R "PING" resolves over the interface
      *>    (§2023:14.9.23.3 SR4e) and dispatches on the object actually held — PB389D's factory —
      *>    so the line is  PING-D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB389I
           CLASS PB389B
           CLASS PB389D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B-ONLY USAGE OBJECT REFERENCE PB389B ONLY.
       01 B       USAGE OBJECT REFERENCE PB389B.
       01 B2      USAGE OBJECT REFERENCE PB389B.
       01 D       USAGE OBJECT REFERENCE PB389D.
       01 F       USAGE OBJECT REFERENCE FACTORY OF PB389B.
       01 R       USAGE OBJECT REFERENCE PB389I.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB389B "NEW" RETURNING B-ONLY.
           INVOKE B-ONLY "WHO".
           INVOKE PB389D "NEW" RETURNING D.
           SET B B2 TO D.
           INVOKE B "WHO".
           INVOKE B2 "WHO".
           INVOKE B "MK".
           INVOKE PB389D "FMK".
           SET R TO B.
           INVOKE R "PING".
           SET F TO PB389D.
           INVOKE F "TAG".
           SET R TO F.
           INVOKE R "PING".
           GOBACK.
       END PROGRAM PB389M.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB389I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE PB389I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB389I.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS PB389I.
       PROCEDURE DIVISION.
       METHOD-ID. TAG.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-B".
       END METHOD TAG.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING-B".
       END METHOD PING.
       METHOD-ID. FMK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 FA  USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       01 FIR USAGE OBJECT REFERENCE PB389I.
       PROCEDURE DIVISION.
       MAIN.
           SET FA TO SELF.
           SET FIR TO FA.
           INVOKE FIR "PING".
       END METHOD FMK.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB389I.
       PROCEDURE DIVISION.
       METHOD-ID. PING.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IPING-B".
       END METHOD PING.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "BASE".
       END METHOD WHO.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A  USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 B3 USAGE OBJECT REFERENCE PB389B.
       01 IR USAGE OBJECT REFERENCE PB389I.
       PROCEDURE DIVISION.
       MAIN.
           SET A TO SELF.
           INVOKE A "WHO".
           SET B3 TO A.
           SET IR TO A.
           INVOKE IR "PING".
       END METHOD MK.
       END OBJECT.
       END CLASS PB389B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389D INHERITS FROM PB389B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB389I
           CLASS PB389B.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. TAG OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FTAG-D".
       END METHOD TAG.
       METHOD-ID. PING OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "PING-D".
       END METHOD PING.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB389I.
       PROCEDURE DIVISION.
       METHOD-ID. PING OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IPING-D".
       END METHOD PING.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DERIVED".
       END METHOD WHO.
       END OBJECT.
       END CLASS PB389D.
*>--- test
*> id: oo_inherit
*> rules: [GR-9.3.6-L2.1, GR-11.3.4-2, GR-13.18.60.4-22]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:11.3/§2023:11.7 (OO COBOL) — INHERITS FROM + polymorphism. DOG INHERITS FROM ANIMAL and
      *> overrides SPEAK; invoking SPEAK through an ANIMAL-typed reference that holds a DOG dispatches to the
      *> override (virtual dispatch). A DOG with no override would inherit ANIMAL.SPEAK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOPOLY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL
           CLASS DOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ANIMAL.
       01 D USAGE OBJECT REFERENCE DOG.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE ANIMAL "NEW" RETURNING A.
           INVOKE A "SPEAK".
           INVOKE DOG "NEW" RETURNING D.
           INVOKE D "SPEAK".
           INVOKE DOG "NEW" RETURNING A.
           INVOKE A "SPEAK".
           GOBACK.
       END PROGRAM OOPOLY.

       IDENTIFICATION DIVISION.
       CLASS-ID. ANIMAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(8) VALUE "GENERIC".
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY MSG.
       END METHOD SPEAK.
       END OBJECT.
       END CLASS ANIMAL.

       IDENTIFICATION DIVISION.
       CLASS-ID. DOG INHERITS FROM ANIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WOOF".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS DOG.
*>--- test
*> id: pb1051_method_by_value_match
*> rules: [GR-9.3.6-L2.1, GR-9.3.6-L2.2, GR-9.3.6-L2.3, GR-9.3.6-L2.4, GR-9.3.6-L2.5, GR-9.3.6-L3.5, GR-13.7.4-4, SR-14.9.23.3-16]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1051 -- BY VALUE method formals in METHOD RESOLUTION (ISO 9.3.6 match rule 5).
      *> 9.3.6 match rule 5 (cite.py --check 9.3.6 "For each parameter that is passed by value there shall be a
      *> corresponding parameter in the invoked method" -> OK 9.3.6 5)): a by-value parameter needs a BY VALUE formal and
      *> "may be a receiving data item in a SET/MOVE statement" with the parameter as the sender - 14.8.2.3.3 rule 2 a)
      *> makes a numeric formal's rule the COMPUTE statement's, so a PIC 9(3) DISPLAY argument conforms to a
      *> PIC S9(4) COMP-5 formal (a NON-EXACT match, bound by step 3/4). The method is INHERITED: it is declared in CBM
      *> and invoked on a DBM object (resolution step 2/4: each inherited class upward is inspected).
      *> Resolution step 5 (cite.py --check 9.3.6 "steps 3 and 4 are repeated, ignoring the requirements specified in
      *> 4c, 4d, 5c and 5d below" -> OK 9.3.6 5)): a literal whose value would TRUNCATE still matches, so
      *> USING BY VALUE 12345 into PIC 9(3) delivers 345 (high-order digits truncated, as MOVE and COMPUTE give).
      *> 13.7.4 GR4 (cite.py --check 13.7.4 "access to formal parameters and the returning item is always
      *> guaranteed" -> OK 13.7.4 4)): the RETURNING item of a method with a BY VALUE formal is delivered.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBM
           CLASS DBM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE DBM.
       01 W3 PIC 9(3) VALUE 321.
       01 SUM-OUT PIC S9(6) COMP-5.
       01 E PIC -(6)9.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE DBM "NEW" RETURNING O.
           INVOKE O "ADD2" USING BY VALUE W3 10 RETURNING SUM-OUT.
           MOVE SUM-OUT TO E.
           DISPLAY "SUM=" E.
           INVOKE O "TR" USING BY VALUE 12345.
           GOBACK.
       END PROGRAM PB1051M.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBM INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ADD2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP-5.
       01 B PIC S9(4) COMP-5.
       01 R PIC S9(6) COMP-5.
       PROCEDURE DIVISION USING BY VALUE A B RETURNING R.
           COMPUTE R = A + B.
       END METHOD ADD2.
       METHOD-ID. TR.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 E PIC 9(3).
       LINKAGE SECTION.
       01 T PIC 9(3).
       PROCEDURE DIVISION USING BY VALUE T.
           MOVE T TO E.
           DISPLAY "T=" E.
       END METHOD TR.
       END OBJECT.
       END CLASS CBM.

       IDENTIFICATION DIVISION.
       CLASS-ID. DBM INHERITS FROM CBM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBM.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS DBM.
*>--- test
*> id: pb1051_universal_by_value_no_match
*> rules: [GR-9.3.6-L2.1, GR-9.3.6-L2.2, GR-9.3.6-L3.5]
*> accept: [2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1051 -- a BY VALUE method formal and a UNIVERSAL object reference.
      *> ISO 14.9.23.3 SR6 (cite.py --check 14.9.23.3 "If identifier-1 references a universal object reference,
      *> neither the BY CONTENT nor the BY VALUE phrase shall be specified and the BY REFERENCE phrase, if not
      *> specified explicitly, is assumed implicitly" -> OK 14.9.23.3 6)): every argument of a universal
      *> invocation is BY REFERENCE. 9.3.6 match rule 3 a) (cite.py --check 9.3.6 "For each parameter of the
      *> invocation that is passed by reference there shall be a corresponding parameter in the invoked method"
      *> -> OK 9.3.6 3)): that parameter must be specified with the BY REFERENCE phrase, so a method whose formal
      *> is BY VALUE does not MATCH, the search ends at resolution step 6) and EC-OO-METHOD is set to exist
      *> (14.9.23.4 GR7 b)). The declarative selects the non-matching INVOKE and RESUME AT NEXT STATEMENT
      *> continues; the BY REFERENCE method of the same class binds and runs.
      >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 N PIC S9(4) COMP-5 VALUE 42.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "NO-MATCH".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE CBU "NEW" RETURNING U.
           INVOKE U "BYVAL" USING N.
           DISPLAY "AFTER-BYVAL".
           INVOKE U "BYREF" USING N.
           DISPLAY "AFTER-BYREF".
           STOP RUN.
       END PROGRAM PB1051U.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBU INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. BYVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING BY VALUE LN.
           DISPLAY "BYVAL RAN".
       END METHOD BYVAL.
       METHOD-ID. BYREF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING BY REFERENCE LN.
           DISPLAY "BYREF RAN".
       END METHOD BYREF.
       END OBJECT.
       END CLASS CBU.
*>--- test
*> id: oo_invoke_content_unsigned_formal
*> rules: [GR-9.3.6-L2.3, GR-14.8.2.3.3-L2.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.8.2.3.3 rule 2a: "If the formal parameter is numeric, the conformance rules are the same as
      *> for a COMPUTE statement with the argument as the sending operand and the corresponding formal
      *> parameter as the receiving operand." COMPUTE's store is the MOVE statement's §2023:14.9.25.4 GR6d.2.b: "When an unsigned numeric
      *> item is the receiving item, the ABSOLUTE VALUE of the sending value is used, and no operational sign
      *> is generated for the receiving item."
      *> So BY CONTENT of a signed −7 into an UNSIGNED PIC 9(4) COMP formal delivers 7, not −7. The argument
      *> and formal agree on digits and scale and differ ONLY in sign, which is precisely the case the
      *> conversion guard used to treat as an identity: it fell through to a plain native copy and −7 arrived
      *> verbatim (every fixed-point usage projects to C# long, so nothing else de-signed it).
      *> A NEGATIVE argument is required — a positive one passes by accident either way, which is why the
      *> second call passes +7: it is the control proving the new conversion does not disturb the case that
      *> already worked. Expected output is SEVEN twice; before the fix the first line was BAD=0007 — note the
      *> displayed image has NO sign (the formal is unsigned, so the image cannot show one) while the stored
      *> value was −7 and the comparison failed. The defect was invisible to a DISPLAY and visible only to a
      *> comparison, which is why the golden tests the value rather than the rendering.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOCONT1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CCONT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CCONT.
       01 S-NEG PIC S9(4) COMP VALUE -7.
       01 S-POS PIC S9(4) COMP VALUE +7.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CCONT "NEW" RETURNING O.
           INVOKE O "TAKE" USING BY CONTENT S-NEG.
           INVOKE O "TAKE" USING BY CONTENT S-POS.
           GOBACK.
       END PROGRAM OOCONT1.

       IDENTIFICATION DIVISION.
       CLASS-ID. CCONT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-U PIC 9(4) COMP.
       PROCEDURE DIVISION USING LK-U.
       MAIN.
           IF LK-U = 7
               DISPLAY "SEVEN"
           ELSE
               DISPLAY "BAD=" LK-U
           END-IF.
       END METHOD TAKE.
       END OBJECT.
       END CLASS CCONT.
*>--- test
*> id: w67q_pb1500_universal_no_match
*> rules: [GR-9.3.6-L2.6, GR-9.3.6-L3.1, GR-9.3.6-L3.3]
*> accept: [2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1500 - ISO §2023:9.3.6 METHOD RESOLUTION through a universal
      *> object reference. The match rules are conditions of resolution:
      *> rule 1 "The number of invocation parameters shall be equal to the
      *> number of parameters defined in the invoked method" (RETURNING
      *> present on both sides or neither), rule 3 c) "is the same class
      *> and category". A method that does not match is not bound; the
      *> search continues up the INHERITS chain (§2023:9.3.6 2)), and when no
      *> class matches, "6) otherwise, the EC-OO-METHOD exception
      *> condition is set to exist" (§2023:14.9.23.4 GR7b). The declarative
      *> on EC-OO-METHOD therefore selects each non-matching INVOKE and
      *> RESUME AT NEXT STATEMENT continues the run unit; the one matching
      *> INVOKE binds and runs. W67QNMD inherits T from W67QNMC, so its
      *> non-matching INVOKE reaches the root through the chain.
      >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W67QNM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W67QNMC
           CLASS W67QNMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U  USAGE OBJECT REFERENCE.
       01 N3 PIC 9(3) VALUE 7.
       01 X3 PIC X(3) VALUE "ABC".
       01 R3 PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       H-P.
           DISPLAY "HANDLED=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           INVOKE W67QNMC "NEW" RETURNING U.
      *>   rule 1: one argument for two non-OPTIONAL formals
           INVOKE U "T" USING N3.
           DISPLAY "AFTER-ARITY".
      *>   rule 1: a RETURNING item where the method declares none
           INVOKE U "M" RETURNING R3.
           DISPLAY "AFTER-RETURNING".
      *>   rule 3: the two arguments' descriptions swapped
           INVOKE U "T" USING X3 N3.
           DISPLAY "AFTER-DESCRIPTION".
      *>   the matching invocation is bound and runs
           INVOKE U "T" USING N3 X3.
           DISPLAY "AFTER-MATCH".
      *>   §2023:9.3.6 2): the subclass declares no T; the inherited T does
      *>   not match either, so the search ends at step 6)
           INVOKE W67QNMD "NEW" RETURNING U.
           INVOKE U "T" USING N3.
           DISPLAY "AFTER-INHERITED".
           INVOKE U "T" USING N3 X3.
           STOP RUN.
       END PROGRAM W67QNM.

       IDENTIFICATION DIVISION.
       CLASS-ID. W67QNMC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "M RAN".
       END METHOD M.
       METHOD-ID. T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9(3).
       01 LX PIC X(3).
       PROCEDURE DIVISION USING LN LX.
           DISPLAY "T:" LN ":" LX.
       END METHOD T.
       END OBJECT.
       END CLASS W67QNMC.

       IDENTIFICATION DIVISION.
       CLASS-ID. W67QNMD INHERITS FROM W67QNMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W67QNMC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. D.
       PROCEDURE DIVISION.
           DISPLAY "D RAN".
       END METHOD D.
       END OBJECT.
       END CLASS W67QNMD.
*>--- test
*> id: pb2076_universal_returning_move_match
*> rules: [GR-9.3.6-L2.6, GR-9.3.6-L3.6, GR-9.3.6-L3.7, SR-14.9.25.3-10]
*> accept: [2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB2076 - 9.3.6 match rules 6 and 7 for the RETURNING
      *> item of an INVOKE through a UNIVERSAL object reference. Rule 7
      *> (cite.py --check 9.3.6 -> OK 9.3.6 7)): a returning item not of
      *> usage OBJECT REFERENCE, POINTER or INDEX needs "a corresponding
      *> specification in the invoked method that may be a sending item in
      *> a MOVE statement with the returning item as the receiving item" -
      *> the MOVE's VALIDITY by 14.9.25.3 (SR2 OK 14.9.25.3 2), SR8 OK
      *> 14.9.25.3 8), SR10 + Table 16 OK 14.9.25.3 10)). No match: the
      *> search goes up the INHERITS chain and "6) otherwise, the
      *> EC-OO-METHOD exception condition is set to exist" (OK 9.3.6 6)).
      *> A MOVE-valid pair MATCHES, binds the method, and 14.8.3.3's
      *> "same ... PICTURE ... USAGE clauses" is then GR7 c)'s
      *> conformance check: EC-OO-UNIVERSAL (OK 14.9.23.4 7)).
      *> DERIVATION:
      *>   RN (9V99)     RETURNING RN 9V99  same description   rn=125
      *>   RN (9V99)     RETURNING RX X(4)  Table 16 Numeric
      *>                 Noninteger -> Alphanumeric "No"     EC-OO-METHOD
      *>   RN (9V99)     RETURNING RB 1(4)  Numeric -> Boolean
      *>                 "No"                                EC-OO-METHOD
      *>   RL (BINARY-LONG) RETURNING RX X(4)  SR8: a numeric or
      *>                 numeric-edited receiver only        EC-OO-METHOD
      *>   RL (BINARY-LONG) RETURNING BL BINARY-LONG  same   bl=42
      *>   RL (BINARY-LONG) RETURNING N8 9(8)  SR8 satisfied, Table 16
      *>                 Numeric -> Numeric "Yes": MATCH; 14.8.3.3
      *>                 USAGE/PICTURE differ                EC-OO-UNIVERSAL
      *>   RX (X(4))     RETURNING RN 9V99  Alphanumeric -> Numeric "Yes":
      *>                 MATCH; PICTURE differs              EC-OO-UNIVERSAL
      *>   RX (X(4))     RETURNING SG (TYPE STRONG T2076)  SR2: a strongly
      *>                 typed receiver takes only a group of the same
      *>                 type                                EC-OO-METHOD
      *>   RX (X(4))     RETURNING RX X(4)  same             rx=WXYZ
      *> Rule 6 (OK 9.3.6 6)): a POINTER or INDEX returning item needs one
      *> that "may be a sending item in a SET statement" - 14.9.39.3:
      *>   RP (POINTER)  RETURNING DPU POINTER  SR17          dpu=ok
      *>   RP (POINTER)  RETURNING DPR (TYPE TPR, POINTER TO T2076)
      *>                 SR19: a restricted receiver takes only a
      *>                 data-pointer restricted to the same type
      *>                 (OK 14.9.39.3 19))                  EC-OO-METHOD
      *>   RI (INDEX)    RETURNING IX INDEX  SR2 class index  ix=ok (no EC)
      *>   RI (INDEX)    RETURNING N8 9(8)  rule 7, and 14.9.25.3 SR1:
      *>                 no MOVE operand of class index      EC-OO-METHOD
      *> A matched-and-bound method runs; one that fails 14.8.3.3 is
      *> stopped by EC-OO-UNIVERSAL BEFORE it runs, so the receiving item
      *> keeps its value: rn=125 after RX RETURNING RN.
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2076M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C2076M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T2076 TYPEDEF STRONG.
          05 T2076-F PIC X(4).
       01 U  USAGE OBJECT REFERENCE.
       01 RX PIC X(4).
       01 RN PIC 9V99.
       01 RB PIC 1(4).
       01 BL USAGE BINARY-LONG.
       01 N8 PIC 9(8).
       01 SG TYPE T2076.
       01 TPR TYPEDEF USAGE POINTER TO T2076.
       01 DPR TYPE TPR.
       01 DPU USAGE POINTER.
       01 IX USAGE INDEX.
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
           INVOKE C2076M "NEW" RETURNING U
           INVOKE U "RN" RETURNING RN
           DISPLAY "rn=" RN
           INVOKE U "RN" RETURNING RX
           INVOKE U "RN" RETURNING RB
           INVOKE U "RL" RETURNING RX
           INVOKE U "RL" RETURNING BL
           IF BL = 42 DISPLAY "bl=42" ELSE DISPLAY "bl=WRONG" END-IF
           INVOKE U "RL" RETURNING N8
           INVOKE U "RX" RETURNING RN
           DISPLAY "rn=" RN
           INVOKE U "RX" RETURNING SG
           INVOKE U "RX" RETURNING RX
           DISPLAY "rx=" RX
           INVOKE U "RP" RETURNING DPU
           IF DPU = NULL DISPLAY "dpu=ok"
           ELSE DISPLAY "dpu=WRONG" END-IF
           INVOKE U "RP" RETURNING DPR
           INVOKE U "RI" RETURNING IX
           DISPLAY "ix=ok"
           INVOKE U "RI" RETURNING N8
           DISPLAY "END".
           STOP RUN.
       END PROGRAM PB2076M.

       IDENTIFICATION DIVISION.
       CLASS-ID. C2076M INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC 9V99.
       PROCEDURE DIVISION RETURNING LN.
           MOVE 1.25 TO LN.
       END METHOD RN.
       METHOD-ID. RL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LL USAGE BINARY-LONG.
       PROCEDURE DIVISION RETURNING LL.
           MOVE 42 TO LL.
       END METHOD RL.
       METHOD-ID. RX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       PROCEDURE DIVISION RETURNING LX.
           MOVE "WXYZ" TO LX.
       END METHOD RX.
       METHOD-ID. RP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP USAGE POINTER.
       PROCEDURE DIVISION RETURNING LP.
           SET LP TO NULL.
       END METHOD RP.
       METHOD-ID. RI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LI USAGE INDEX.
       PROCEDURE DIVISION RETURNING LI.
           CONTINUE.
       END METHOD RI.
       END OBJECT.
       END CLASS C2076M.
*>--- test
*> id: pb1112_active_class_universal
*> rules: [GR-9.3.6-L3.3]
*> accept: [2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB1112 (universal leg) / PB480 - an ACTIVE-CLASS formal reached through a UNIVERSAL object
      *> reference. 9.3.6 match rule 3 d) 4.: "If the parameter in the invoked method is described with the
      *> ACTIVE-CLASS phrase and FACTORY phrase is not specified, the corresponding parameter shall evaluate to an
      *> object reference of the same class specified in the invocation" (cite.py --check 9.3.6 -> OK 9.3.6 3) d) 4.),
      *> and 5.: with the FACTORY phrase it "shall evaluate to an object reference to the factory of the class
      *> specified in the invocation" (OK 9.3.6 3) d) 5.)). Through a universal receiver the class is a run-time fact
      *> - "it is the class of the actual object referenced at runtime that is used in resolving a method
      *> invocation" (9.3.6) - so the rule is a condition on the argument's VALUE, evaluated at run time; a method
      *> whose argument fails it does not match, and "6) otherwise, the EC-OO-METHOD exception condition is set to
      *> exist" (OK 9.3.6 6)). Before the fix the formal was keyed by its CONTAINING class, so the argument's
      *> description decided instead of its object.
      *> DERIVATION (C1112U declares TA and TF; D1112U inherits them):
      *>   U = a C1112U, argument a C1112U                      -> TA-RAN
      *>   U = a C1112U, argument a D1112U (another class)      -> EC-OO-METHOD
      *>   U = a D1112U, argument a D1112U (the invoked class)  -> TA-RAN
      *>   U = a D1112U, argument a C1112U                      -> EC-OO-METHOD
      *>   U = a C1112U, FACTORY formal, argument C1112U's factory object -> TF-RAN
      *>   U = a C1112U, FACTORY formal, argument an instance   -> EC-OO-METHOD
      *> EC-OO-UNIVERSAL checking is OFF (kb/Work PB2985): with it on, 14.9.23.4 GR7 c) applies 14.8.2.3.2 rule 4 to
      *> the bound method, and a universal invoking reference is none of the invocations rule 4 a) / b) admit, so every
      *> TA-RAN / TF-RAN case here would be EC-OO-UNIVERSAL (pb2985_active_class_formal_universal_invocation). This
      *> case keeps witnessing the MATCH alone: unchecked, a method that matches runs.
       >>TURN EC-OO CHECKING ON
       >>TURN EC-OO-UNIVERSAL CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1112U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1112U
           CLASS D1112U.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 UC USAGE OBJECT REFERENCE.
       01 UD USAGE OBJECT REFERENCE.
       01 FC USAGE OBJECT REFERENCE.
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
           INVOKE C1112U "NEW" RETURNING UC
           INVOKE D1112U "NEW" RETURNING UD
           INVOKE UC "FactoryObject" RETURNING FC
           INVOKE UC "TA" USING UC
           INVOKE UC "TA" USING UD
           INVOKE UD "TA" USING UD
           INVOKE UD "TA" USING UC
           INVOKE UC "TF" USING FC
           INVOKE UC "TF" USING UC
           DISPLAY "END".
           STOP RUN.
       END PROGRAM PB1112U.

       IDENTIFICATION DIVISION.
       CLASS-ID. C1112U INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LA USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING LA.
           DISPLAY "TA-RAN".
       END METHOD TA.
       METHOD-ID. TF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LF USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION USING LF.
           DISPLAY "TF-RAN".
       END METHOD TF.
       END OBJECT.
       END CLASS C1112U.

       IDENTIFICATION DIVISION.
       CLASS-ID. D1112U INHERITS FROM C1112U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1112U.
       END CLASS D1112U.
*>--- test
*> id: w61b-pb1166-invoke-currency-dpc
*> rules: [GR-9.3.6-L3.3, GR-14.8.2.3.2-L2.2, GR-14.8.3.3-2, GR-14.8.3.3-L2.1, GR-14.8.3.3-L2.2, GR-14.8.3.3-L2.3]
*> portable: unverified
*>---
      *> kb/Work PB1166 - the INVOKE lane (§2023:14.8.2.3.2 BY REFERENCE and
      *> §2023:14.8.3.3 RETURNING), the REJECT half.
      *>   cite.py --check 14.8.3.3 "Currency symbols match if and only if
      *>     the corresponding currency strings are the same"      OK 1)
      *>   cite.py --check 14.8.3.3 "Period picture symbols match if and
      *>     only if"                                               OK 2)
      *>   cite.py --check 14.8.2.3.2 "Comma picture symbols match if and
      *>     only if the DECIMAL-POINT IS COMMA clause is in effect for
      *>     both the activating and the activated runtime elements or
      *>     for neither of them"                                   OK 2) b)
      *> The class says CURRENCY "EUR" under the symbol $ and DECIMAL-POINT
      *> IS COMMA; this program says neither. Every pair below has the SAME
      *> character-string on both sides, so each refusal can only come from
      *> the axis it names:
      *>   GETC  RETURNING $$$9.99 - the symbols stand for "EUR" vs "$".
      *>   GETE  RETURNING Z9,99   - DPC in effect for one element only;
      *>         before PB1166 it ran and the receiver read 1234 for 12,34.
      *>   TAKE  USING BY REFERENCE Z9.99 - the same, the argument lane.
      *>   TAKEA USING BY REFERENCE A(5) into X(5) - two PICTURE clauses.
      *> Each is the §2023:14.8.2.3.2 / §2023:14.8.3.3 conformance diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BNEGINV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W61BNEGINVC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O   USAGE OBJECT REFERENCE W61BNEGINVC.
       01 RCU PIC $$$9.99.
       01 RDP PIC Z9,99.
       01 ADP PIC Z9.99.
       01 AAL PIC A(5).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE W61BNEGINVC "NEW" RETURNING O
           INVOKE O "GETC" RETURNING RCU
           INVOKE O "GETE" RETURNING RDP
           INVOKE O "TAKE" USING ADP
           INVOKE O "TAKEA" USING AAL
           STOP RUN.
       END PROGRAM W61BNEGINV.
       IDENTIFICATION DIVISION.
       CLASS-ID. W61BNEGINVC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "EUR" WITH PICTURE SYMBOL "$"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC PIC $$$9.99.
       PROCEDURE DIVISION RETURNING LC.
           MOVE 1 TO LC.
       END METHOD GETC.
       METHOD-ID. GETE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LE PIC Z9,99.
       PROCEDURE DIVISION RETURNING LE.
           MOVE 12,34 TO LE.
       END METHOD GETE.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LT PIC Z9.99.
       PROCEDURE DIVISION USING LT.
           MOVE 1 TO LT.
       END METHOD TAKE.
       METHOD-ID. TAKEA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(5).
       PROCEDURE DIVISION USING LX.
           MOVE "A" TO LX.
       END METHOD TAKEA.
       END OBJECT.
       END CLASS W61BNEGINVC.
*>--- test
*> id: pb480_universal_match_relations
*> rules: [GR-9.3.6-L3.3, GR-14.9.23.4-7]
*> accept: [2014, 2023]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB480, PB5686 - the 2014 and 2023 answer; COBOL-2002 binds by the method-name (9.3.5 of 2002) and has its own
      *> golden, 14.8.22@2002-INVOKE-STATEMENT/pb5686_universal_name_binding.
      *> kb/Work PB480 - an INVOKE through a UNIVERSAL object reference asks the standard's TWO relations of the
      *> argument and the formal: 9.3.6's MATCH (resolution - a method that does not match is not bound, and when no
      *> class has one, "6) otherwise, the EC-OO-METHOD exception condition is set to exist", cite.py --check 9.3.6
      *> -> OK 9.3.6 6)) and, of the bound method, 14.8.2 / 14.8.3's CONFORMANCE (14.9.23.4 GR7 c): "the rules for
      *> conformance specified in 14.8.2, Parameters and 14.8.3, Returning items apply", cite.py --check 14.9.23.4
      *> -> OK 14.9.23.4 7)), a violation of which is EC-OO-UNIVERSAL. Before the fix one descriptor STRING compared
      *> for equality stood for both: national / boolean / numeric-edited / LOCALE arguments were refused at compile
      *> time (COBOL0866), a group matched a PIC X of its width, a smaller formal group did not match, and a
      *> class-typed RETURNING item into a universal receiver raised EC-OO-UNIVERSAL.
      *> Match rule 3 c) "is the same class and category" (OK 9.3.6 3) c)) and 3 e) "has the same ALIGNED, ANY
      *> LENGTH, BLANK WHEN ZERO, DYNAMIC LENGTH, JUSTIFIED, PICTURE, SIGN, and USAGE clauses" (OK 9.3.6 3)): a group
      *> carries none of them, so two groups match whatever their sizes and a group never matches a PIC X(n).
      *> 14.8.2.2 rule 1: "the formal parameter shall be described with the same number or a smaller number of bytes
      *> as the corresponding argument" (OK 14.8.2.2 1)); 14.2.3 GR8 "as if the formal parameter occupies the same
      *> storage area as the argument" (OK 14.2.3 8)), so a smaller formal's store reaches the leading positions.
      *> 8.5.2.1: "Both the class and the category of a strongly-typed group item are the type-name specified in the
      *> TYPE clause" (OK 8.5.2.1) - a plain group does not match a strong formal; two equivalent declarations of
      *> one type-name are the same type (8.5.3.1).
      *> 14.8.2.3.2 "Additionally" c): "A national group item matches an elementary data item of usage national
      *> described with the same number of national character positions" (OK 14.8.2.3.2 2)).
      *> 14.8.3.3 rule 1: an object-reference returning item conforms "as if a SET statement were performed" (OK
      *> 14.8.3.3 1)) - SET universal TO a class-typed reference is legal.
      *> DERIVATION:
      *>   TN  N(3) into N(3): match, conforms                         -> TN:ABC, a=XYZ
      *>   TB  1(4) into 1(4)                                          -> TB:1010, b=0101
      *>   TE  ZZ9.99 holding 12.5 into ZZ9.99                         -> TE: 12.50, e=  3.25
      *>   TL  LOCALE IS US SIZE 8 into LOCALE IS US2 SIZE 8, both "en-US" (rule 3 e) 3.) -> TL:  $10.00
      *>   TP  8-character group into a 4-character group: match; rule 1 -> TP:ABCD, p=WXYZEFGH
      *>   TW  4-character group into an 8-character group: match; rule 1 violated -> EC-OO-UNIVERSAL
      *>   TQ  3-position national group into a 4-position one: a national group is "described with PICTURE N(m)"
      *>       (13.18.29.4 GR2 b), OK 13.18.29.4 2) b)), so N(3) is not N(4): no match (3 e)) -> EC-OO-METHOD
      *>       (kb/Work PB2077: the typed lane's answer; one relation for both lanes)
      *>   TG  PIC X(4) into a group formal: no match (PICTURE on one side) -> EC-OO-METHOD
      *>   TX  group into a PIC X(4) formal: no match -> EC-OO-METHOD
      *>   TS  strong group of an equivalent type -> TS:WXYZ; a plain group -> EC-OO-METHOD
      *>   TR  a 4-character group returned into PIC X(4) (14.8.3.2: same length) -> r=RRRR
      *>   TC  an object reference described C480A returned into a universal one -> SAME
      *>   New invoked with an argument: no match (rule 1) -> EC-OO-METHOD
       >>TURN EC-OO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB480A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US IS "en-US".
       REPOSITORY.
           CLASS C480A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 S1 PIC X(4).
       01 U  USAGE OBJECT REFERENCE.
       01 R  USAGE OBJECT REFERENCE.
       01 A  PIC N(3) USAGE NATIONAL VALUE N"ABC".
       01 B  PIC 1(4) VALUE B"1010".
       01 E  PIC ZZ9.99.
       01 LV PIC $Z9.99 LOCALE IS US SIZE IS 8.
       01 P.
          05 P1 PIC X(8) VALUE "ABCDEFGH".
       01 W.
          05 W1 PIC X(4) VALUE "ABCD".
       01 Q GROUP-USAGE NATIONAL.
          05 Q1 PIC N(3) VALUE N"ABC".
       01 X  PIC X(4) VALUE "ABCD".
       01 SV TYPE ST-T.
       01 RX PIC X(4).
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
           MOVE 12.5 TO E
           MOVE 10 TO LV
           INVOKE C480A "NEW" RETURNING U
           INVOKE U "TN" USING A
           DISPLAY "a=" A
           INVOKE U "TB" USING B
           DISPLAY "b=" B
           INVOKE U "TE" USING E
           DISPLAY "e=" E
           INVOKE U "TL" USING LV
           INVOKE U "TP" USING P
           DISPLAY "p=" P
           INVOKE U "TW" USING W
           INVOKE U "TQ" USING Q
           INVOKE U "TG" USING X
           INVOKE U "TX" USING W
           MOVE "WXYZ" TO S1 OF SV
           INVOKE U "TS" USING SV
           INVOKE U "TS" USING W
           INVOKE U "TR" RETURNING RX
           DISPLAY "r=" RX
           INVOKE U "TC" RETURNING R
           IF R = U DISPLAY "SAME" ELSE DISPLAY "OTHER" END-IF
           INVOKE U "NEW" USING X RETURNING R
           DISPLAY "END".
           STOP RUN.
       END PROGRAM PB480A.

       IDENTIFICATION DIVISION.
       CLASS-ID. C480A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE US2 IS "en-US".
       REPOSITORY.
           CLASS BASE
           CLASS C480A.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST-T TYPEDEF STRONG.
          05 S1 PIC X(4).
       PROCEDURE DIVISION.
       METHOD-ID. TN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC N(3) USAGE NATIONAL.
       PROCEDURE DIVISION USING LN.
           DISPLAY "TN:" LN
           MOVE N"XYZ" TO LN.
       END METHOD TN.
       METHOD-ID. TB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LB PIC 1(4).
       PROCEDURE DIVISION USING LB.
           DISPLAY "TB:" LB
           MOVE B"0101" TO LB.
       END METHOD TB.
       METHOD-ID. TE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LE PIC ZZ9.99.
       PROCEDURE DIVISION USING LE.
           DISPLAY "TE:" LE
           MOVE 3.25 TO LE.
       END METHOD TE.
       METHOD-ID. TL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LL PIC $Z9.99 LOCALE IS US2 SIZE IS 8.
       PROCEDURE DIVISION USING LL.
           DISPLAY "TL:" LL.
       END METHOD TL.
       METHOD-ID. TP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LP.
          05 LP1 PIC X(4).
       PROCEDURE DIVISION USING LP.
           DISPLAY "TP:" LP
           MOVE "WXYZ" TO LP.
       END METHOD TP.
       METHOD-ID. TW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LW.
          05 LW1 PIC X(8).
       PROCEDURE DIVISION USING LW.
           DISPLAY "TW:" LW.
       END METHOD TW.
       METHOD-ID. TQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LQ GROUP-USAGE NATIONAL.
          05 LQ1 PIC N(4).
       PROCEDURE DIVISION USING LQ.
           DISPLAY "TQ:" LQ.
       END METHOD TQ.
       METHOD-ID. TG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG.
          05 LG1 PIC X(4).
       PROCEDURE DIVISION USING LG.
           DISPLAY "TG:" LG.
       END METHOD TG.
       METHOD-ID. TX.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(4).
       PROCEDURE DIVISION USING LX.
           DISPLAY "TX:" LX.
       END METHOD TX.
       METHOD-ID. TS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS TYPE ST-T.
       PROCEDURE DIVISION USING LS.
           DISPLAY "TS:" S1 OF LS.
       END METHOD TS.
       METHOD-ID. TR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR.
          05 LR1 PIC X(4).
       PROCEDURE DIVISION RETURNING LR.
           MOVE "RRRR" TO LR1.
       END METHOD TR.
       METHOD-ID. TC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC USAGE OBJECT REFERENCE C480A.
       PROCEDURE DIVISION RETURNING LC.
           SET LC TO SELF.
       END METHOD TC.
       END OBJECT.
       END CLASS C480A.
*>--- test
*> id: w61b_pb1166_picture_identity
*> rules: [GR-9.3.6-L3.3, SR-14.8.2.2-1, GR-14.8.2.3.2-L2.2, GR-14.8.3.3-L2.1, GR-14.8.3.3-L2.2, GR-14.8.3.3-L2.3, GR-14.8.3.3-L3.2, GR-14.8.3.3-L3.3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1166 - "the same PICTURE clause" across source
      *> elements, and the bit / national group pairing, the ACCEPT half.
      *>   cite.py --check 14.8.2.3.2 "Currency symbols match if and only
      *>     if the corresponding currency strings are the same"  OK 2) a)
      *>   cite.py --check 14.8.2.3.2 "Comma picture symbols match if and
      *>     only if the DECIMAL-POINT IS COMMA clause is in effect for both
      *>     the activating and the activated runtime elements or for
      *>     neither of them"                                      OK 2) b)
      *>   cite.py --check 14.8.2.3.2 "A bit group item matches an
      *>     elementary bit data item described with the same number of
      *>     boolean positions"                                    OK 2) b)
      *>   cite.py --check 14.8.3.3 "A national group item matches an
      *>     elementary data item of usage national described with the
      *>     same number of national character positions"          OK 3)
      *>   cite.py --check 14.8.2.1 "A bit group or national group is
      *>     treated as an elementary item"                        OK NOTE
      *> Legs, each derived from the rule, each able to fail:
      *>  CUR  the program's symbol U and the class's symbol $ both stand
      *>       for "USD" - different SYMBOLS, the same currency STRING, so
      *>       rule 2 a) makes the pictures match: the RETURNING compiles
      *>       and delivers the class's 12,34 edited as " USD12,34" under
      *>       the receiver's own U9.99 mask (a refusal, or a mask read in
      *>       the other alphabet, fails the leg).
      *>  DPC  DECIMAL-POINT IS COMMA is in effect for BOTH elements, so
      *>       rule 2 b) makes Z9,99 match Z9,99: 12,34 arrives as 12,34.
      *>  NG   a national group BY REFERENCE into a PIC N(5) formal and a
      *>       PIC N(5) argument into a national-group formal: 5 national
      *>       positions each side, so "Additionally" c) makes them match.
      *>       The callee sees the caller's five characters in order and
      *>       its store comes home in order - the elementary alphabet on
      *>       both ends (the storage image would interleave NUL bytes).
      *>  BG   the bit twin: GROUP-USAGE BIT of 8 boolean positions against
      *>       PIC 1(8) USAGE BIT, "Additionally" b).
      *>  RN   a national group RETURNING into a PIC N(5) receiver and the
      *>       reverse, §2023:14.8.3.3 "Additionally" 3), CALL ... AS NESTED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BPB1166.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "U"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS W61BPB1166C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE W61BPB1166C.
       01 RCUR PIC UUU9,99.
       01 RDPC PIC Z9,99.
       01 GN GROUP-USAGE NATIONAL.
          05 GN1 PIC N(2).
          05 GN2 PIC N(3).
       01 EN PIC N(5).
       01 GB GROUP-USAGE BIT.
          05 GB1 PIC 1(4).
          05 GB2 PIC 1(4).
       01 EB PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE W61BPB1166C "NEW" RETURNING O
           INVOKE O "GETC" RETURNING RCUR
           DISPLAY "CUR [" RCUR "]"
           INVOKE O "GETD" RETURNING RDPC
           DISPLAY "DPC [" RDPC "]"
           MOVE N"VWXYZ" TO GN
           INVOKE O "TAKEN" USING GN
           DISPLAY "NG1 [" GN1 "][" GN2 "]"
           MOVE N"PQRST" TO EN
           INVOKE O "TAKEG" USING EN
           DISPLAY "NG2 [" EN "]"
           MOVE B"11000011" TO GB
           INVOKE O "TAKEB" USING GB
           DISPLAY "BG1 [" GB1 "][" GB2 "]"
           MOVE B"10100101" TO EB
           INVOKE O "TAKEBG" USING EB
           DISPLAY "BG2 [" EB "]"
           CALL "W61BRN" AS NESTED RETURNING GN
           DISPLAY "RN1 [" GN1 "][" GN2 "]"
           CALL "W61BRG" AS NESTED RETURNING EN
           DISPLAY "RN2 [" EN "]"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BRN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC N(5).
       PROCEDURE DIVISION RETURNING LN.
       P.
           MOVE N"ABCDE" TO LN
           GOBACK.
       END PROGRAM W61BRN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W61BRG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG GROUP-USAGE NATIONAL.
          05 LG1 PIC N(2).
          05 LG2 PIC N(3).
       PROCEDURE DIVISION RETURNING LG.
       P.
           MOVE N"FG" TO LG1
           MOVE N"HIJ" TO LG2
           GOBACK.
       END PROGRAM W61BRG.
       END PROGRAM W61BPB1166.
       IDENTIFICATION DIVISION.
       CLASS-ID. W61BPB1166C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURRENCY SIGN IS "USD" WITH PICTURE SYMBOL "$"
           DECIMAL-POINT IS COMMA.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LC PIC $$$9,99.
       PROCEDURE DIVISION RETURNING LC.
           MOVE 12,34 TO LC.
       END METHOD GETC.
       METHOD-ID. GETD.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LD PIC Z9,99.
       PROCEDURE DIVISION RETURNING LD.
           MOVE 12,34 TO LD.
       END METHOD GETD.
       METHOD-ID. TAKEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PN PIC N(5).
       PROCEDURE DIVISION USING PN.
           DISPLAY "TAKEN sees [" PN "]"
           MOVE N"KLMNO" TO PN.
       END METHOD TAKEN.
       METHOD-ID. TAKEG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PG GROUP-USAGE NATIONAL.
          05 PG1 PIC N(2).
          05 PG2 PIC N(3).
       PROCEDURE DIVISION USING PG.
           DISPLAY "TAKEG sees [" PG1 "][" PG2 "]"
           MOVE N"UV" TO PG1.
       END METHOD TAKEG.
       METHOD-ID. TAKEB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PE PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING PE.
           DISPLAY "TAKEB sees [" PE "]"
           MOVE B"11110000" TO PE.
       END METHOD TAKEB.
       METHOD-ID. TAKEBG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 PB GROUP-USAGE BIT.
          05 PB1 PIC 1(4).
          05 PB2 PIC 1(4).
       PROCEDURE DIVISION USING PB.
           DISPLAY "TAKEBG sees [" PB1 "][" PB2 "]"
           MOVE B"0000" TO PB1.
       END METHOD TAKEBG.
       END OBJECT.
       END CLASS W61BPB1166C.
*>--- test
*> id: pb1063-program-pointer-by-content-sr22
*> rules: [GR-9.3.6-L3.4]
*> portable: unverified
*>---
      *> kb/Work PB1063, the program-pointer arm of the same SET question.
      *> ISO 14.8.2.3.3 2) makes a BY CONTENT argument into a pointer
      *> formal "the same as if a SET statement were performed", and
      *> 14.9.39.3 SR22: "If identifier-7 references a restricted
      *> program-pointer, identifier-8 shall be the predefined address
      *> NULL or shall reference a program-pointer and the
      *> program-prototypes associated with identifier-7 and identifier-8
      *> shall have the same signature." LQ is restricted to N1063T; PU is
      *> unrestricted, associated with no program-prototype, so the INVOKE
      *> is COBOL0828 (before the fix only the category was compared).
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1063T IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM N1063T.
       IDENTIFICATION DIVISION.
       CLASS-ID. N1063Q INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           PROGRAM N1063T.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT IS TYPEDEF USAGE PROGRAM-POINTER TO N1063T.
       PROCEDURE DIVISION.
       METHOD-ID. MQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LQ TYPE PPT.
       PROCEDURE DIVISION USING BY REFERENCE LQ.
           DISPLAY "IN-MQ"
           GOBACK.
       END METHOD MQ.
       END OBJECT.
       END CLASS N1063Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1063P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS N1063Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PU USAGE PROGRAM-POINTER.
       01 O USAGE OBJECT REFERENCE N1063Q.
       PROCEDURE DIVISION.
           INVOKE N1063Q "NEW" RETURNING O
           INVOKE O "MQ" USING BY CONTENT PU
           STOP RUN.
       END PROGRAM N1063P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N1063T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM N1063T.
