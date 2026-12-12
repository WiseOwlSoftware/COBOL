*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1274-property-accessor-redefined-without-override
*> rules: [GR-13.18.42.4-1]
*> portable: unverified
*>---
      *> kb/Work PB1274 - ISO/IEC 1989:2023 section 11.7.3 SR4 a): "if this method definition is contained in a class
      *> definition, no inherited method shall have the same method resolution signature as the method declared by
      *> this method definition" (unless OVERRIDE is specified).  Section 13.18.42.4 GR1: "If the GET phrase is not
      *> specified, the PROPERTY clause causes a method to be defined for the containing object".
      *>   cite.py: OK  11.7.3 4) a)  /  OK  13.18.42.4 1)
      *> The superclass's PROPERTY clause defines GET PROPERTY N; the subclass redefines it without OVERRIDE.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274RS INHERITS FROM PB1274RB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1274RB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9.
       PROCEDURE DIVISION RETURNING LK.
       MAIN.
           MOVE 9 TO LK.
       END METHOD.
       END OBJECT.
       END CLASS PB1274RS.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274RB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1274RB.
*>--- test
*> id: message-tag-property
*> rules: [GR-13.18.42.4-1, GR-13.18.42.4-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-5 - 13.18.42.4 GR1 and GR2 define the implicit GET and SET methods of a PROPERTY clause,
      *> and for a subject "of class index, message-tag, object, or pointer" the definition is a SET statement, not a MOVE
      *> (cite.py --check 13.18.42.4 OK, GR 1): the implicit GET is "SET LS-data-name TO data-name" and the implicit SET
      *> the reverse. MT is a level-1 USAGE MESSAGE-TAG item in the object's working storage, so both implicit methods
      *> are SETs over the tag. A fresh object's tag holds the NULL content (the implementation's initial state, as for a
      *> working-storage tag in message-tag-usage), so the read through the property finds it NULL, and a write of NULL
      *> through the property leaves it NULL.
      *> Derived: GET NULL, then SET NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTPROP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS MTPROPC
           PROPERTY MT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE MTPROPC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE MTPROPC "NEW" RETURNING A.
           IF MT OF A = NULL
              DISPLAY "GET NULL"
           END-IF
           SET MT OF A TO NULL
           IF MT OF A = NULL
              DISPLAY "SET NULL"
           END-IF
           GOBACK.
       END PROGRAM MTPROP.

       IDENTIFICATION DIVISION.
       CLASS-ID. MTPROPC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT USAGE MESSAGE-TAG PROPERTY.
       END OBJECT.
       END CLASS MTPROPC.
*>--- test
*> id: pb1274_property_accessor_override
*> rules: [GR-13.18.42.4-1, GR-13.18.42.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1274 -- the accessor a PROPERTY clause defines is a
      *> superclass method like any other, so a subclass may OVERRIDE it.
      *> ISO 13.18.42.4 GR1: "If the GET phrase is not specified, the
      *> PROPERTY clause causes a method to be defined for the containing
      *> object"; 8.4.3.9.1: "a method implicitly generated for a data
      *> item described with the PROPERTY clause"; 11.7.3 SR3: "If the
      *> OVERRIDE phrase is specified, there shall be a method with the
      *> same method resolution signature" -- here the clause's GET.
      *> The subclass PB1274D is written BEFORE its superclass PB1274C:
      *> the rosters are resolved once every class's data has bound, so
      *> source order does not matter.  Expected values:
      *>   D=9  N OF a PB1274D object: the GET runs (8.4.3.9.4 GR1) and
      *>        resolves to the subclass's override (9.3.6), MOVE 9.
      *>   C=1  N OF a PB1274C object: the clause's implicit GET, which
      *>        returns N (VALUE 1).
      *>   C=5  after MOVE 5 TO N OF B, the clause's implicit SET stored
      *>        5 (13.18.42.4 GR2) and the implicit GET returns it.
      *>   D=9  the override ignores the stored value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1274P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1274C
           CLASS PB1274D
           PROPERTY N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1274D.
       01 B USAGE OBJECT REFERENCE PB1274C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1274D "NEW" RETURNING A.
           INVOKE PB1274C "NEW" RETURNING B.
           DISPLAY "D=" N OF A.
           DISPLAY "C=" N OF B.
           MOVE 5 TO N OF B.
           DISPLAY "C=" N OF B.
           MOVE 7 TO N OF A.
           DISPLAY "D=" N OF A.
           GOBACK.
       END PROGRAM PB1274P.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274D INHERITS FROM PB1274C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1274C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY N OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9.
       PROCEDURE DIVISION RETURNING LK.
       MAIN.
           MOVE 9 TO LK.
       END METHOD.
       END OBJECT.
       END CLASS PB1274D.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1274C.
*>--- test
*> id: pb1274-property-final-accessor-override
*> rules: [GR-13.18.42.4-3]
*> portable: unverified
*>---
      *> kb/Work PB1274 - ISO/IEC 1989:2023 section 13.18.42.4 GR3: "If the FINAL phrase is specified, the implicit
      *> method definitions generated by the PROPERTY clause shall include the FINAL phrase in their METHOD-ID
      *> paragraphs."  Section 11.7.3 SR3: "If the OVERRIDE phrase is specified, there shall be a method with the same
      *> method resolution signature ... The method in the superclass shall not be defined with the FINAL clause."
      *>   cite.py: OK  13.18.42.4 3)  /  OK  11.7.3 3)
      *> The subclass overrides the FINAL accessor that PROPERTY IS FINAL defines.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274FB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY IS FINAL.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1274FB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274FS INHERITS FROM PB1274FB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1274FB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY N OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9.
       PROCEDURE DIVISION RETURNING LK.
       MAIN.
           MOVE 9 TO LK.
       END METHOD.
       END OBJECT.
       END CLASS PB1274FS.
*>--- test
*> id: pb1273-property-in-method-storage
*> rules: [SR-13.18.42.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1273 — ISO/IEC 1989:2023 §2023:13.18.42.3 SR1: "The PROPERTY clause may be specified only in the
      *> working-storage section of a factory definition or an instance definition." N is in a METHOD's
      *> LOCAL-STORAGE. Before the fix the clause was silently inert there (and in a program's working storage).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1273NLM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1273NLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1273NLC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1273NLC "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM PB1273NLM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1273NLC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N PIC 9 VALUE 3 PROPERTY.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1273NLC.
*>--- test
*> id: pb1273_property_subject
*> rules: [SR-13.18.42.3-1, SR-13.18.42.3-3, SR-13.18.42.3-5]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB1273 — the PROPERTY clause's subject is the entry that carries it, and §2023:13.18.42.3's syntax
      *> rules admit exactly these shapes:
      *>   N  — an elementary item SUBORDINATE to a group, uniquely named, not subject to OCCURS: SR2 ("shall not be
      *>        specified for data items subject to an OCCURS clause") and SR3 ("only for an elementary item whose
      *>        name does not require qualification for uniqueness of reference") are both met. GET and SET.
      *>   K  — an item in a CONSTANT RECORD WITH NO SET: SR5 ("If the PROPERTY clause is specified in a data item
      *>        described with the CONSTANT RECORD clause, or in any data item subordinate to a data item described
      *>        with the CONSTANT RECORD clause, the SET phrase shall be specified") — a GET accessor only.
      *>   M  — R1's other member, no clause: no accessor; N2 — a method's LOCAL-STORAGE item, which SR1 ("only in
      *>        the working-storage section of a factory definition or an instance definition") keeps out of the
      *>        object's property name space.
      *> Hand-derived stdout (§2023:13.18.42.4 GR1/GR2 — the implicit GET returns the item, the implicit SET moves to it):
      *>   N=7 K=4
      *>   N=3 K=4
      *>   SHOW N=3 N2=9
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1273PM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1273PC
           PROPERTY N
           PROPERTY K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1273PC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1273PC "NEW" RETURNING A.
           DISPLAY "N=" N OF A " K=" K OF A.
           MOVE 3 TO N OF A.
           DISPLAY "N=" N OF A " K=" K OF A.
           INVOKE A "SHOW".
           GOBACK.
       END PROGRAM PB1273PM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1273PC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
          05 M PIC X VALUE "A".
          05 N PIC 9 VALUE 7 PROPERTY.
       01 CR CONSTANT RECORD.
          05 K PIC 9 VALUE 4 PROPERTY WITH NO SET.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 N2 PIC 9 VALUE 9.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SHOW N=" N " N2=" N2.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1273PC.
*>--- test
*> id: pb1273-property-under-occurs
*> rules: [SR-13.18.42.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1273 — ISO/IEC 1989:2023 §2023:13.18.42.3 SR2: "The PROPERTY clause shall not be specified for data
      *> items subject to an OCCURS clause." E is subject to T's OCCURS by subordination. Before the fix only the
      *> subject's OWN OCCURS was asked, so this reached the C# backend and failed there (CS0103).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1273NOM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1273NOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1273NOC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1273NOC "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM PB1273NOM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1273NOC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 T OCCURS 3.
             10 E PIC 9 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1273NOC.
*>--- test
*> id: pb1273-property-name-needs-qualification
*> rules: [SR-13.18.42.3-3]
*> portable: unverified
*>---
      *> kb/Work PB1273 — ISO/IEC 1989:2023 §2023:13.18.42.3 SR3: "The PROPERTY clause may be specified only for an
      *> elementary item whose name does not require qualification for uniqueness of reference." N names two items.
      *> Before the fix the accessor bound the FIRST N in tree order — R1's, the one WITHOUT the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1273NQM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1273NQC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1273NQC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1273NQC "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM PB1273NQM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1273NQC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
          05 N PIC X VALUE "A".
       01 R2.
          05 N PIC 9 VALUE 7 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1273NQC.
*>--- test
*> id: pb1274-property-name-of-later-superclass
*> rules: [SR-13.18.42.3-4]
*> portable: unverified
*>---
      *> kb/Work PB1274 - ISO/IEC 1989:2023 section 13.18.42.3 SR4: "The data-name for the subject of the entry shall
      *> not be the same as a property-name defined in a superclass."
      *>   cite.py: OK  13.18.42.3 4)
      *> The subclass is written BEFORE its superclass; both describe N with the PROPERTY clause.  The rule is about the
      *> class hierarchy, not the order of the source, so it is refused whichever class comes first.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274OS INHERITS FROM PB1274OB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1274OB.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1274OS.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274OB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1274OB.
*>--- test
*> id: pb1273-property-constant-record-without-no-set
*> rules: [SR-13.18.42.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1273 — ISO/IEC 1989:2023 §2023:13.18.42.3 SR5: "If the PROPERTY clause is specified in a data item
      *> described with the CONSTANT RECORD clause, or in any data item subordinate to a data item described with the
      *> CONSTANT RECORD clause, the SET phrase shall be specified." N lacks WITH NO SET. It compiled clean before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1273NCM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1273NCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1273NCC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1273NCC "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM PB1273NCM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1273NCC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CR CONSTANT RECORD.
          05 N PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1273NCC.
*>--- test
*> id: pb1273-property-active-class
*> rules: [SR-13.18.42.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1273 — ISO/IEC 1989:2023 §2023:13.18.42.3 SR6: "The PROPERTY clause shall not be specified for data
      *> items of usage object reference described with an ACTIVE-CLASS phrase." It compiled clean before.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1273NAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1273NAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE PB1273NAC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1273NAC "NEW" RETURNING A.
           CONTINUE.
           STOP RUN.
       END PROGRAM PB1273NAM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1273NAC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE ACTIVE-CLASS PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           CONTINUE.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB1273NAC.
