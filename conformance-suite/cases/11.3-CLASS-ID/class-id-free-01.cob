*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: oo-multi-base-inherits
*> rules: [FMT-11.3.2]
*> portable: unverified
*>---
*> The below-edition twin of pb5580_multiple_inheritance (kb/Work PB5580): a CLASS-ID with two superclasses
*> (ISO §2023:11.3.2, the INHERITS repetition) is object orientation, a COBOL-2002 introduction, so at --std 85 the
*> class definition itself is refused (COBOL0900). From 2002 multiple class inheritance is implemented.
CLASS-ID. MULTIBASE INHERITS FROM BASEA BASEB.
END CLASS MULTIBASE.
CLASS-ID. BASEA.
END CLASS BASEA.
CLASS-ID. BASEB.
END CLASS BASEB.
*>--- test
*> id: pb2937_skeleton_bodies_bind_as_themselves
*> rules: [GR-11.3.4-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB2937 -- an UNEXPANDED parameterized class binds its
      *> method BODIES as itself (OO deep-dive D12 determination 6), so
      *> every rule of their text is asked, and a statement that reaches
      *> a method through a parameter-name waits for an expansion:
      *> 9.3.8.2.4 (cite.py OK) treats the definition "as if the actual
      *> parameter classes or interfaces were substituted for the
      *> parameters". PB2937SK writes its formals in every such
      *> statement position, all legal in an expansion whose actuals fit:
      *> an INVOKE through a formal-typed reference (a literal argument
      *> included), SUPER and B OF SUPER over the formal superclass B,
      *> an INVOKE of the formal class-name E (11.3.4 GR6, cite.py OK:
      *> a parameter-name stands where an object-class-name is
      *> permitted), SELF of a method only B can define, an inline
      *> invocation and an object property through a formal, SET of the
      *> factory object of E, SET between descriptions that name the
      *> same formal (one class, whatever it is) and between different
      *> formals (E's actual may implement I's). Each of those nested
      *> in an IF, EVALUATE or inline PERFORM defers alone, and so does
      *> an IF whose condition reads through a formal (they drew a
      *> false internal error COBOL2362). PB2937SC has a WRITTEN
      *> superclass, so its SUPER "SHOW" binds against PB2937SB here.
      *> Neither is expanded, so neither creates a class or displays.
      *> PI is an ordinary class spelled like the zero-argument
      *> intrinsic PI: a class-name is a user-defined word (8.3.2.1),
      *> and INVOKE PI "NEW" names the class (it drew COBOL1543).
      *> EXPECTED OUTPUT: PB2937SM creates a PI and invokes its SHOW,
      *> which displays "PI-OK", then displays "PB2937-OK".
       IDENTIFICATION DIVISION.
       CLASS-ID. PB2937SB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "SB".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB2937SB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB2937SK INHERITS FROM B USING B E I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS B
           CLASS E
           INTERFACE I
           PROPERTY SZP.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE E.
       PROCEDURE DIVISION RETURNING R.
           INVOKE E "NEW" RETURNING R.
           ADD 1 TO CNT.
       END METHOD MAKE.
       END FACTORY.
       OBJECT.
           IMPLEMENTS I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM USAGE OBJECT REFERENCE E.
       01 ITF  USAGE OBJECT REFERENCE I.
       01 FAC  USAGE OBJECT REFERENCE FACTORY OF E.
       01 ONE  USAGE OBJECT REFERENCE E ONLY.
       01 ANY1 USAGE OBJECT REFERENCE.
       01 CNT2 PIC 9.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE E.
       01 Y USAGE OBJECT REFERENCE E ONLY.
       PROCEDURE DIVISION USING X Y RAISING E.
           SET ITEM TO X.
           SET ONE TO Y.
           SET ANY1 TO ITEM.
           SET ITF TO ITEM.
           IF ITEM = NULL DISPLAY "NULL" END-IF.
           IF ITEM = X DISPLAY "SAME" END-IF.
       END METHOD PUT.
       METHOD-ID. SHOW OVERRIDE.
       PROCEDURE DIVISION.
           INVOKE ITEM "SHOW".
           INVOKE ITEM "SZ" USING 3 RETURNING CNT2.
           INVOKE SUPER "SHOW".
           INVOKE B OF SUPER "SHOW".
           INVOKE SELF "PUT" USING ITEM ONE.
           INVOKE SELF "ONLY-B-HAS-IT".
           INVOKE E "NEW" RETURNING ITEM.
           INVOKE FAC "NEW" RETURNING ITEM.
           SET FAC TO E.
           SET ANY1 TO ITEM AS E.
           MOVE ITEM :: "SZ" TO CNT2.
           MOVE CNT2 TO SZP OF ITEM.
           IF CNT2 = 1 MOVE CNT2 TO SZP OF ITEM END-IF.
           EVALUATE TRUE WHEN CNT2 = 1
               INVOKE ITEM "SHOW"
               MOVE SZP OF ITEM TO CNT2 END-EVALUATE.
           PERFORM UNTIL CNT2 = 1
               MOVE ITEM :: "SZ" TO CNT2 END-PERFORM.
           IF ITEM :: "SZ" = 1 MOVE 1 TO CNT2 END-IF.
           RAISE ITEM.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB2937SK.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB2937SC INHERITS FROM PB2937SB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB2937SB
           CLASS T.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 HELD USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW OVERRIDE.
       PROCEDURE DIVISION.
           INVOKE SUPER "SHOW".
           INVOKE HELD "SHOW".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB2937SC.

       IDENTIFICATION DIVISION.
       CLASS-ID. PI INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "PI-OK".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PI.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2937SM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PI.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PI "NEW" RETURNING O.
           INVOKE O "SHOW".
           DISPLAY "PB2937-OK".
           GOBACK.
       END PROGRAM PB2937SM.
*>--- test
*> id: pb303_as_class_id_literal
*> rules: [SR-11.3.3-1, FMT-11.3.2]
*> portable: unverified
*>---
       *> kb/Work PB303 - the AS-phrase literal screen is ONE screen serving five
       *> clauses that state one rule.  Each paragraph gets its own negative so a
       *> regression that unwires ONE call site cannot hide behind the other four.
       *> ISO 11.3.3 syntax rule 1 is the ONE clause of the five that states the rule
       *> WITHOUT the zero-length half: "Literal-1 shall be an alphanumeric literal or a
       *> national literal and shall not be a figurative constant."  The figurative half
       *> it DOES state is pinned here; 2023/pb303_as_class_id_zero_length_accepted pins
       *> the half it omits, so the asymmetry is observable from both sides.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB303CQ AS ZERO.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB303CQ.
*>--- test
*> id: pb303_as_class_id_zero_length_accepted
*> rules: [SR-11.3.3-1, GR-11.3.4-1]
*> accept: [2023]
*> portable: unverified
*>---
       *> kb/Work PB303 - the deliberate asymmetry of ISO 11.3.3 syntax rule 1.
       *>
       *> Four of the five id paragraphs state the AS-literal rule as "shall be an
       *> alphanumeric literal or a national literal and shall be neither a figurative
       *> constant nor a zero-length literal" (11.10.3 SR1, 11.5.3 SR1, 11.6.3 SR1,
       *> 11.7.3 SR1).  11.3.3 SR1 states it WITHOUT the zero-length half: "shall be an
       *> alphanumeric literal or a national literal and shall not be a figurative
       *> constant."  Verified against the PRINTED page, not the transcription.
       *>
       *> So a zero-length AS literal on CLASS-ID is LEGAL and this program compiles and
       *> runs, while negative/pb303_as_literal_zero_length rejects the identical literal
       *> on PROGRAM-ID.  Without this golden the shared screen could silently reject it
       *> everywhere and every other test would stay green - the rejecting side is the
       *> side tests naturally cover.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB303CZ AS "" INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PB303CZM.
       PROCEDURE DIVISION.
       CZ-P.
           DISPLAY "CLASS-ID-ZERO-LENGTH-AS-ACCEPTED".
           GOBACK.
       END METHOD PB303CZM.
       END OBJECT.
       END CLASS PB303CZ.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB303CZP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB303CZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-OBJ USAGE OBJECT REFERENCE PB303CZ.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB303CZ "NEW" RETURNING WS-OBJ.
           INVOKE WS-OBJ "PB303CZM".
           GOBACK.
       END PROGRAM PB303CZP.
*>--- test
*> id: pb1505-class-inherits-itself
*> rules: [SR-11.3.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1505 - ISO/IEC 1989:2023 section 11.3.3 SR3: "Object-class-name-2 shall not be the name of the class
      *> declared by this class definition."
      *>   cite.py: OK  11.3.3 3)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1505S INHERITS FROM PB1505S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1505S.
       END CLASS PB1505S.
*>--- test
*> id: pb1505-parameterized-class-inherits-itself
*> rules: [SR-11.3.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1505 - ISO/IEC 1989:2023 section 11.3.3 SR3: "Object-class-name-2 shall not be the name of the class
      *> declared by this class definition."  The rule is a syntax rule of the CLASS-ID paragraph, whose general format
      *> (11.3.2) includes the USING phrase, so it governs a parameterized class definition too, expanded or not.
      *>   cite.py: OK  11.3.3 3)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1505P INHERITS FROM PB1505P USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1505P
           CLASS T.
       END CLASS PB1505P.
*>--- test
*> id: l1-class-id-inherits-cycle-indirect
*> rules: [SR-11.3.3-4]
*> portable: unverified
*>---
      *> ISO §2023:11.3.3 SR4 — object-class-name-2 shall not inherit from
      *> object-class-name-1 INDIRECTLY.
      *>   cite.py --check 11.3.3 "Object-class-name-2 shall not inherit
      *>     from object-class-name-1 directly or indirectly." -> OK 4)
      *>   cite.py --check 11.3.3 "Object-class-name-2 shall be the name
      *>     of a class specified in the REPOSITORY paragraph of this
      *>     source element." -> OK 2)
      *> Three classes, a cycle of length three:
      *>   L1CXA INHERITS FROM L1CXC
      *>   L1CXB INHERITS FROM L1CXA
      *>   L1CXC INHERITS FROM L1CXB
      *> For L1CXA's CLASS-ID, object-class-name-2 is L1CXC; L1CXC
      *> inherits from L1CXB, which inherits from L1CXA - L1CXC inherits
      *> from L1CXA INDIRECTLY (through one intermediate class), so SR4
      *> is violated; no pair of the three inherits from each other
      *> directly in both directions, so only the "indirectly" arm of SR4
      *> can reject this source. SR2 (each base is in its REPOSITORY) and
      *> SR3 (no class names itself) are satisfied.
      *> The .err holds the rule the cycle arm names (COBOL2791 is
      *> shared by the SR3, SR4 and SR7 arms; see the -direct twin).
      *> Reject-at names 2002 onward: class definitions are COBOL-2002.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1CXA INHERITS FROM L1CXC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1CXC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK-A.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A".
       END METHOD SPEAK-A.
       END OBJECT.
       END CLASS L1CXA.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1CXB INHERITS FROM L1CXA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1CXA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK-B.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "B".
       END METHOD SPEAK-B.
       END OBJECT.
       END CLASS L1CXB.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1CXC INHERITS FROM L1CXB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1CXB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK-C.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "C".
       END METHOD SPEAK-C.
       END OBJECT.
       END CLASS L1CXC.
*>--- test
*> id: pb1505-class-inherits-cycle
*> rules: [SR-11.3.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1505 - ISO/IEC 1989:2023 section 11.3.3 SR4: "Object-class-name-2 shall not inherit from
      *> object-class-name-1 directly or indirectly."
      *>   cite.py: OK  11.3.3 4)
      *> PB1505A inherits from PB1505B, which inherits from PB1505A.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1505A INHERITS FROM PB1505B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1505B.
       END CLASS PB1505A.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1505B INHERITS FROM PB1505A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1505A.
       END CLASS PB1505B.
*>--- test
*> id: pb1505-parameterized-class-inherits-final
*> rules: [SR-11.3.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1505 - ISO/IEC 1989:2023 section 11.3.3 SR5: "Object-class-name-2 shall not be the name of a class
      *> defined with the FINAL clause."  A syntax rule of every CLASS-ID paragraph, the parameterized (USING) form
      *> included, whether or not anything expands it.
      *>   cite.py: OK  11.3.3 5)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1505F FINAL.
       END CLASS PB1505F.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1505Q INHERITS FROM PB1505F USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1505F
           CLASS T.
       END CLASS PB1505Q.
*>--- test
*> id: pb759_parameterized_class
*> rules: [SR-11.3.3-8, GR-11.3.4-5, GR-11.3.4-6, GR-11.6.4-3, GR-11.6.4-4, SR-12.3.8.3-4, SR-12.3.8.3-7, GR-12.3.8.4-1, GR-12.3.8.4-3, GR-12.3.8.4-4, GR-12.3.8.4-5, GR-12.3.8.4-7, GR-12.3.8.4-8, FMT-11.3.2, FMT-11.6.2, FMT-12.3.8.2, DOC-A.1-138, DOC-A.1-201]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB759 -- PARAMETERIZED classes and interfaces, and their EXPANSION.  ISO 11.3.2 and 11.6.2
      *> print `[ USING { parameter-name-1 } ... ]` on the CLASS-ID and INTERFACE-ID paragraphs, and 12.3.8.2
      *> prints the class-specifier / interface-specifier `[ EXPANDS name USING { class | interface } ... ]`.
      *> Before PB759 neither parsed: `CLASS-ID. C USING P.` was COBOL0307 "a period may be missing".
      *>   PB759HOLD  USING ELEM   -- a parameterized class: instance data typed by the formal, a factory
      *>                              counter, and an INVOKE through the formal-typed reference
      *>   PB759LOUD  INHERITS B USING B -- the formal in the INHERITS position (11.3.4 GR6: a parameter-name
      *>                              may be specified wherever an object-class-name is permitted)
      *>   PB759IPUT  USING T      -- a parameterized interface, expanded in TWO source elements under ONE name
      *>   PB759HOLD-LOUD          -- an expansion whose actual parameter is itself an expansion
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  12.3.8.4 GR5: "The class object-class-name-1 is created from the
      *> parameterized class object-class-name-2 by replacing each specification of the formal parameter by
      *> the corresponding actual parameter", and 9.3.12: "An expansion of a parameterized class is treated in
      *> all respects the same as if it were a class that is not a parameterized class".  So PB759HOLD-BOX is
      *> PB759HOLD with ELEM read as PB759BOX: PUT stores B, SHOW-IT invokes PB759BOX's SHOW -> "BOX 042";
      *> PB759HOLD-TXT the same over PB759TXT -> "TXT".  PB759LOUD-BOX INHERITS PB759BOX, so SETV is the
      *> inherited method and SHOW is the OVERRIDE, which displays LOUD and then INVOKEs SUPER -> "LOUD" /
      *> "BOX 007"; PB759HOLD-LOUD holds that object and SHOW-IT dispatches to the same override (9.3.6
      *> runtime-class dispatch) -> "LOUD" / "BOX 007".  9.3.12: each expansion "has its own factory object
      *> and is completely separate from any other instance of the same parameterized class" -> BUMP counts
      *> 1, 2 on PB759HOLD-BOX and starts again at 1 on PB759HOLD-TXT and PB759HOLD-LOUD.  9.3.13: the two
      *> `INTERFACE PB759IPUT-BOX EXPANDS PB759IPUT USING PB759BOX` specifiers (PB759PUTTER's and PB759M's)
      *> name "the same interface instance", so the PB759PUTTER object that IMPLEMENTS the one is a valid
      *> value of P, typed by the other -> "PUTTER PUT" / "BOX 042".
       IDENTIFICATION DIVISION.
       CLASS-ID. PB759BOX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. SETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 NUM PIC 9(3).
       PROCEDURE DIVISION USING NUM.
           MOVE NUM TO V.
       END METHOD SETV.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "BOX " V.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB759BOX.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB759TXT INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "TXT".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB759TXT.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB759IPUT USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING X.
       END METHOD PUT.
       END INTERFACE PB759IPUT.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB759HOLD INHERITS FROM BASE USING ELEM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS ELEM.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
           ADD 1 TO CNT.
           DISPLAY "COUNT " CNT.
       END METHOD BUMP.
       END FACTORY.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE ELEM.
       PROCEDURE DIVISION USING X.
           SET ITEM TO X.
       END METHOD PUT.
       METHOD-ID. SHOW-IT.
       PROCEDURE DIVISION.
           INVOKE ITEM "SHOW".
       END METHOD SHOW-IT.
       END OBJECT.
       END CLASS PB759HOLD.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB759LOUD INHERITS B USING B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS B.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "LOUD".
           INVOKE SUPER "SHOW".
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB759LOUD.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB759PUTTER INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB759BOX
           INTERFACE PB759IPUT
           INTERFACE PB759IPUT-BOX EXPANDS PB759IPUT USING PB759BOX.
       OBJECT.
           IMPLEMENTS PB759IPUT-BOX.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE PB759BOX.
       PROCEDURE DIVISION USING X.
           DISPLAY "PUTTER PUT".
           INVOKE X "SHOW".
       END METHOD PUT.
       END OBJECT.
       END CLASS PB759PUTTER.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB759M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB759BOX
           CLASS PB759TXT
           CLASS PB759HOLD
           CLASS PB759LOUD
           CLASS PB759PUTTER
           INTERFACE PB759IPUT
           CLASS PB759HOLD-BOX EXPANDS PB759HOLD USING PB759BOX
           CLASS PB759HOLD-TXT EXPANDS PB759HOLD USING PB759TXT
           CLASS PB759LOUD-BOX EXPANDS PB759LOUD USING PB759BOX
           CLASS PB759HOLD-LOUD EXPANDS PB759HOLD USING PB759LOUD-BOX
           INTERFACE PB759IPUT-BOX EXPANDS PB759IPUT USING PB759BOX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B  USAGE OBJECT REFERENCE PB759BOX.
       01 T  USAGE OBJECT REFERENCE PB759TXT.
       01 L  USAGE OBJECT REFERENCE PB759LOUD-BOX.
       01 HB USAGE OBJECT REFERENCE PB759HOLD-BOX.
       01 HT USAGE OBJECT REFERENCE PB759HOLD-TXT.
       01 HL USAGE OBJECT REFERENCE PB759HOLD-LOUD.
       01 P  USAGE OBJECT REFERENCE PB759IPUT-BOX.
       PROCEDURE DIVISION.
           INVOKE PB759BOX "NEW" RETURNING B.
           INVOKE B "SETV" USING 42.
           INVOKE PB759TXT "NEW" RETURNING T.
           INVOKE PB759HOLD-BOX "NEW" RETURNING HB.
           INVOKE HB "PUT" USING B.
           INVOKE HB "SHOW-IT".
           INVOKE PB759HOLD-TXT "NEW" RETURNING HT.
           INVOKE HT "PUT" USING T.
           INVOKE HT "SHOW-IT".
           INVOKE PB759LOUD-BOX "NEW" RETURNING L.
           INVOKE L "SETV" USING 7.
           INVOKE L "SHOW".
           INVOKE PB759HOLD-LOUD "NEW" RETURNING HL.
           INVOKE HL "PUT" USING L.
           INVOKE HL "SHOW-IT".
           INVOKE PB759HOLD-BOX "BUMP".
           INVOKE PB759HOLD-BOX "BUMP".
           INVOKE PB759HOLD-TXT "BUMP".
           INVOKE PB759HOLD-LOUD "BUMP".
           INVOKE PB759PUTTER "NEW" RETURNING P.
           INVOKE P "PUT" USING B.
           GOBACK.
       END PROGRAM PB759M.
