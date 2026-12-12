      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5580_multiple_inheritance
      *> rules: [2002-FMT-11.2.1, 2002-GR-11.2.3-2, 2002-GR-11.2.3-4, 2002-GR-11.6.3-2, 2002-SR-8.4.2.8.2-4, 2002-GR-8.4.2.8.3-4, 2002-SR-11.3.2-2, GR-11.3.4-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5580 - multiple class inheritance (mandatory at 2002:
      *> section 3.1 makes only the communication facility optional).
      *> P58D INHERITS FROM P58B P58C; P58B and P58C both inherit P58A.
      *> Each expected line is derived from the 2002 text:
      *> SHOW A/B/C AAAA/BBBB/CCCC - section 9.3.9 "The subclass has all
      *>   the methods defined for the inherited class definition or
      *>   definitions" and all their data: SETA/SETB/SETC store into
      *>   the P58A, P58B and P58C data of the one P58D object.
      *> C GETC CCCC / C GETA AAAA - 11.2.3 GR4 "only one copy of the
      *>   data for that class is added": P58A reached through P58B
      *>   (SETA) and through P58C (GETA) is ONE copy, so AAAA, not ----.
      *> C SEES P58D CCCC - P58C's CWHO runs on a P58D: 8.4.2.8.3 GR2,
      *>   SELF resolves against the runtime class, so WHO is P58D's
      *>   override (11.6.3 GR2) even from P58C's inherited method.
      *> A WHO P58D / U GETC CCCC - the object referenced through the
      *>   superclass P58A and through a universal reference is the same
      *>   P58D object (9.3.5: the class of the actual object binds).
      *> SUPER P58B WHO P58B - 8.4.2.8.3 GR4 "the search for the method
      *>   shall include only those methods defined for class-name-1"
      *>   (8.4.2.8.2 SR4: P58B is in the INHERITS clause).
      *> C SEES P58D CCCC (second) - P58C OF SUPER "CWHO".
      *> D GETC CCCC / D2 GETC ZZZZ - each instance object has its own
      *>   copy of inherited data (9.3.9).
      *> P58D BUMP 0001, 0002 / P58C BUMP 0001 / S BUMP 0003 - the
      *>   factory data FC of P58C, inherited by P58D's factory, is
      *>   "distinct from the copy belonging to a factory object of an
      *>   inherited class" (9.3.9); S is P58D's factory through the
      *>   interface P58I it IMPLEMENTS with the BUMP it inherits from
      *>   its SECOND superclass (11.3.2 SR2: inherited methods are in
      *>   the factory interface).
      *> A TAG FINAL - P58A's FINAL TAG reaches P58D through both
      *>   P58B and P58C: 11.2.2 SR6, second sentence, "it may be
      *>   specified with the FINAL clause".
      *> Fails if the second superclass's methods or data are missing,
      *> if P58A's data is doubled, if SELF in an inherited method does
      *> not dispatch to P58D, if a qualified SUPER searches the wrong
      *> class, or if the factory data is shared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58A
           CLASS P58C
           CLASS P58D
           INTERFACE P58I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  USAGE OBJECT REFERENCE P58D.
       01 D2 USAGE OBJECT REFERENCE P58D.
       01 C  USAGE OBJECT REFERENCE P58C.
       01 A  USAGE OBJECT REFERENCE P58A.
       01 U  USAGE OBJECT REFERENCE.
       01 S  USAGE OBJECT REFERENCE P58I.
       01 X  PIC X(4).
       01 N  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P58D "NEW" RETURNING D.
           INVOKE D "SETA" USING "AAAA".
           INVOKE D "SETB" USING "BBBB".
           INVOKE D "SETC" USING "CCCC".
           INVOKE D "SHOW".
           SET C TO D.
           INVOKE C "GETC" RETURNING X.
           DISPLAY "C GETC " X.
           INVOKE C "GETA" RETURNING X.
           DISPLAY "C GETA " X.
           INVOKE C "CWHO".
           SET A TO D.
           INVOKE A "WHO" RETURNING X.
           DISPLAY "A WHO " X.
           SET U TO D.
           INVOKE U "GETC" RETURNING X.
           DISPLAY "U GETC " X.
           INVOKE D "WHO2".
           INVOKE P58D "NEW" RETURNING D2.
           INVOKE D2 "SETC" USING "ZZZZ".
           INVOKE D "GETC" RETURNING X.
           DISPLAY "D GETC " X.
           INVOKE D2 "GETC" RETURNING X.
           DISPLAY "D2 GETC " X.
           INVOKE P58D "BUMP" RETURNING N.
           DISPLAY "P58D BUMP " N.
           INVOKE P58D "BUMP" RETURNING N.
           DISPLAY "P58D BUMP " N.
           INVOKE P58C "BUMP" RETURNING N.
           DISPLAY "P58C BUMP " N.
           SET S TO P58D.
           INVOKE S "BUMP" RETURNING N.
           DISPLAY "S BUMP " N.
           INVOKE D "TAG".
           GOBACK.
       END PROGRAM PB5580M.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P58I.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
       END METHOD BUMP.
       END INTERFACE P58I.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO V.
       END METHOD SETA.
       METHOD-ID. GETA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE V TO R.
       END METHOD GETA.
       METHOD-ID. WHO.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "P58A" TO R.
       END METHOD WHO.
       METHOD-ID. TAG FINAL.
       PROCEDURE DIVISION.
           DISPLAY "A TAG FINAL".
       END METHOD TAG.
       END OBJECT.
       END CLASS P58A.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58B INHERITS FROM P58A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58A.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO V.
       END METHOD SETB.
       METHOD-ID. GETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE V TO R.
       END METHOD GETB.
       METHOD-ID. WHO OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "P58B" TO R.
       END METHOD WHO.
       END OBJECT.
       END CLASS P58B.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58C INHERITS FROM P58A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58A.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FC PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO FC.
           MOVE FC TO R.
       END METHOD BUMP.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO V.
       END METHOD SETC.
       METHOD-ID. GETC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE V TO R.
       END METHOD GETC.
       METHOD-ID. CWHO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
           INVOKE SELF "WHO" RETURNING W.
           DISPLAY "C SEES " W " " V.
       END METHOD CWHO.
       END OBJECT.
       END CLASS P58C.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58D INHERITS FROM P58B P58C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58B
           CLASS P58C
           INTERFACE P58I.
       IDENTIFICATION DIVISION.
       FACTORY. IMPLEMENTS P58I.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "P58D" TO R.
       END METHOD WHO.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(4).
       PROCEDURE DIVISION.
           INVOKE SELF "GETA" RETURNING T.
           DISPLAY "SHOW A " T.
           INVOKE SELF "GETB" RETURNING T.
           DISPLAY "SHOW B " T.
           INVOKE SELF "GETC" RETURNING T.
           DISPLAY "SHOW C " T.
       END METHOD SHOW.
       METHOD-ID. WHO2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(4).
       PROCEDURE DIVISION.
           INVOKE P58B OF SUPER "WHO" RETURNING T.
           DISPLAY "SUPER P58B WHO " T.
           INVOKE P58C OF SUPER "CWHO".
       END METHOD WHO2.
       END OBJECT.
       END CLASS P58D.
      *>--- test
      *> id: g2-classid-as-externalized
      *> rules: [2002-GR-11.2.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:11.2.3 GR1 - "Class-name-1 names the class declared by this
      *> class definition. However, literal-1, if specified, is the name of
      *> the class that is externalized to the operating environment."
      *> The class is declared as G2CLN AS "G2CLNEXT"; the client program
      *> names it only through its externalized name, CLASS K AS "G2CLNEXT"
      *> (§2002:12.2.7.3 GR2: literal-1 "is the externalized name by which
      *> the class ... is known to the operating environment"). Fails if
      *> the literal is not the externalized name (K would name no class:
      *> the run directory's control with AS "G2CLN" is refused, COBOL5962)
      *> or if the method of class G2CLN is not reached: the one output
      *> line is HI FROM G2CLN.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CLN AS "G2CLNEXT" INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HI.
       PROCEDURE DIVISION.
           DISPLAY "HI FROM G2CLN".
       END METHOD HI.
       END OBJECT.
       END CLASS G2CLN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CLAS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K AS "G2CLNEXT".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE K.
       PROCEDURE DIVISION.
           INVOKE K "NEW" RETURNING O
           INVOKE O "HI"
           GOBACK.
       END PROGRAM G2CLAS.
      *>--- test
      *> id: pb5580-base-through-an-ancestor-at-85
      *> rules: [2002-GR-11.2.3-2]
      *> portable: unverified
      *>---
      *> The below-edition twin of pb5580_base_through_an_ancestor
      *> (kb/Work PB5580): a class whose INHERITS clause names two
      *> superclasses, reaching the standard class BASE only through
      *> the second, is object orientation, a COBOL-2002 introduction,
      *> so at --std 85 the class definition itself is refused
      *> (COBOL0900). From 2002 it compiles and runs.
       IDENTIFICATION DIVISION.
       CLASS-ID. P58WZ.
       END CLASS P58WZ.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58WA INHERITS FROM P58WZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58WZ.
       END CLASS P58WA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58WB INHERITS FROM P58WZ BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58WZ
           CLASS BASE.
       END CLASS P58WB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58WC INHERITS FROM P58WA P58WB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58WA
           CLASS P58WB.
       END CLASS P58WC.
      *>--- test
      *> id: pb6804-second-arm-overrides-new-at-85
      *> rules: [2002-GR-11.2.3-2]
      *> portable: unverified
      *>---
      *> The below-edition twin of pb6804_second_arm_overrides_new
      *> (kb/Work PB6804): a class, its INHERITS clause naming two
      *> superclasses and a NEW OVERRIDE, is object orientation, a
      *> COBOL-2002 introduction, so at --std 85 the class definition
      *> itself is refused (COBOL0900). From 2002 it compiles and runs.
       IDENTIFICATION DIVISION.
       CLASS-ID. P685D INHERITS FROM P685B P685C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P685B
           CLASS P685C.
       END CLASS P685D.
       IDENTIFICATION DIVISION.
       CLASS-ID. P685B INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS P685B.
       IDENTIFICATION DIVISION.
       CLASS-ID. P685C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. NEW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           INVOKE SUPER "NEW" RETURNING R.
       END METHOD NEW.
       END FACTORY.
       END CLASS P685C.
      *>--- test
      *> id: pb5580_base_through_an_ancestor
      *> rules: [2002-GR-11.2.3-2, 2002-GR-11.2.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5580 - a class of two superclasses that reaches the
      *> standard class BASE through the second, whose own lineage
      *> orders a class the two share otherwise. P58VC INHERITS FROM
      *> P58VA P58VB; P58VA and P58VB each inherit P58VZ, and P58VB
      *> also BASE. P58VC's lineage is P58VC P58VA P58VZ P58VB BASE
      *> (2002 9.3.5 item L2.2, depth first and left to right); 11.2.3
      *> GR2 inherits each class of it according to 9.3.9, so P58VC
      *> "has all the methods" and "all the data definitions" of
      *> P58VA, P58VZ and P58VB, and New (16.2.1) through BASE.
      *> Expected lines:
      *> A AAAA, B BBBB, Z ZZZZ - one P58VC object holds the data of
      *>   all three (9.3.9), each followed by WHO P58VA: SELF "WHO"
      *>   binds on the runtime class (8.4.2.8.3 GR2), whose lineage
      *>   inspects P58VA first, even from P58VB's and P58VZ's own
      *>   methods.
      *> Z YYYY / B ==== - O2 has its own copy of the data (9.3.9:
      *>   "Each instance object has its own copy of inherited data").
      *> Z ZZZZ / B BBBB again - O through references of class P58VZ
      *>   and P58VB (9.3.5: the class of the object binds).
      *> B ==== / Z ---- with WHO P58VB - a P58VB object of its own,
      *>   whose lineage P58VB P58VZ BASE puts its own WHO first.
      *> Fails if such a class is refused (it was COBOL8989 until the
      *> class it derives from could be an ancestor), or if the data
      *> or the method order follows the derivation instead of the
      *> INHERITS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580V.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58VZ
           CLASS P58VB
           CLASS P58VC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE P58VC.
       01 O2 USAGE OBJECT REFERENCE P58VC.
       01 Z  USAGE OBJECT REFERENCE P58VZ.
       01 B  USAGE OBJECT REFERENCE P58VB.
       PROCEDURE DIVISION.
           INVOKE P58VC "NEW" RETURNING O.
           INVOKE P58VC "NEW" RETURNING O2.
           INVOKE O "SETA" USING "AAAA".
           INVOKE O "SETB" USING "BBBB".
           INVOKE O "SETZ" USING "ZZZZ".
           INVOKE O2 "SETZ" USING "YYYY".
           INVOKE O "SHOWA".
           INVOKE O "SHOWB".
           INVOKE O "SHOWZ".
           INVOKE O2 "SHOWZ".
           INVOKE O2 "SHOWB".
           SET Z TO O.
           INVOKE Z "SHOWZ".
           SET B TO O.
           INVOKE B "SHOWB".
           INVOKE P58VB "NEW" RETURNING B.
           INVOKE B "SHOWB".
           INVOKE B "SHOWZ".
           GOBACK.
       END PROGRAM PB5580V.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58VZ.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ZV PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETZ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO ZV.
       END METHOD SETZ.
       METHOD-ID. SHOWZ.
       PROCEDURE DIVISION.
           DISPLAY "Z " ZV.
           INVOKE SELF "WHO".
       END METHOD SHOWZ.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "WHO P58VZ".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58VZ.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58VA INHERITS FROM P58VZ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58VZ.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AV PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO AV.
       END METHOD SETA.
       METHOD-ID. SHOWA.
       PROCEDURE DIVISION.
           DISPLAY "A " AV.
           INVOKE SELF "WHO".
       END METHOD SHOWA.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "WHO P58VA".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58VA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58VB INHERITS FROM P58VZ BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58VZ
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BV PIC X(4) VALUE "====".
       PROCEDURE DIVISION.
       METHOD-ID. SETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO BV.
       END METHOD SETB.
       METHOD-ID. SHOWB.
       PROCEDURE DIVISION.
           DISPLAY "B " BV.
           INVOKE SELF "WHO".
       END METHOD SHOWB.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "WHO P58VB".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58VB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58VC INHERITS FROM P58VA P58VB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58VA
           CLASS P58VB.
       END CLASS P58VC.
      *>--- test
      *> id: pb5580_base_through_second_superclass
      *> rules: [2002-GR-11.2.3-2, 2002-GR-11.2.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB5580 - a class whose SECOND superclass alone brings
      *> the standard class BASE. P58GC INHERITS FROM P58GA P58GB; only
      *> P58GB inherits BASE, so New (16.2.1) reaches P58GC through its
      *> second superclass (2002 9.3.9: the subclass "inherits from one
      *> or more classes" and "has all the methods defined for the
      *> inherited class definition or definitions"). Expected lines:
      *> A AAAA / B BBBB - one P58GC object holds P58GA's and P58GB's
      *>   data (11.2.3 GR2, 9.3.9).
      *> WHO P58GA after each - SELF "WHO" binds on the runtime class
      *>   (8.4.2.8.3 GR2); P58GC's lineage inspects P58GA before P58GB
      *>   (9.3.5 item L2.2, left to right), so P58GA's WHO, even from
      *>   P58GB's own SHOWB.
      *> A ZZZZ / B ==== - O2 has its own copy of each class's data
      *>   (9.3.9: "Each instance object has its own copy").
      *> the third pair - the same object through references of class
      *>   P58GA and P58GB (9.3.5: the class of the object binds).
      *> BUMP 1, 2, then 1 - P58GC's factory has its own copy of
      *>   P58GA's factory data (9.3.9), distinct from P58GA's.
      *> Fails if a class of several superclasses must name the one
      *> that inherits BASE first, or if the data or the method order
      *> follows the derivation instead of the INHERITS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5580G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58GA
           CLASS P58GB
           CLASS P58GC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O  USAGE OBJECT REFERENCE P58GC.
       01 O2 USAGE OBJECT REFERENCE P58GC.
       01 A  USAGE OBJECT REFERENCE P58GA.
       01 B  USAGE OBJECT REFERENCE P58GB.
       01 N  PIC 9.
       PROCEDURE DIVISION.
           INVOKE P58GC "NEW" RETURNING O.
           INVOKE P58GC "NEW" RETURNING O2.
           INVOKE O "SETA" USING "AAAA".
           INVOKE O "SETB" USING "BBBB".
           INVOKE O2 "SETA" USING "ZZZZ".
           INVOKE O "SHOWA".
           INVOKE O "SHOWB".
           INVOKE O2 "SHOWA".
           INVOKE O2 "SHOWB".
           SET A TO O.
           INVOKE A "SHOWA".
           SET B TO O.
           INVOKE B "SHOWB".
           INVOKE P58GC "BUMP" RETURNING N.
           DISPLAY "P58GC BUMP " N.
           INVOKE P58GC "BUMP" RETURNING N.
           DISPLAY "P58GC BUMP " N.
           INVOKE P58GA "BUMP" RETURNING N.
           DISPLAY "P58GA BUMP " N.
           GOBACK.
       END PROGRAM PB5580G.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58GA.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FN PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           ADD 1 TO FN.
           MOVE FN TO R.
       END METHOD BUMP.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AV PIC X(4) VALUE "----".
       PROCEDURE DIVISION.
       METHOD-ID. SETA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO AV.
       END METHOD SETA.
       METHOD-ID. SHOWA.
       PROCEDURE DIVISION.
           DISPLAY "A " AV.
           INVOKE SELF "WHO".
       END METHOD SHOWA.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "WHO P58GA".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58GA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58GB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BV PIC X(4) VALUE "====".
       PROCEDURE DIVISION.
       METHOD-ID. SETB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(4).
       PROCEDURE DIVISION USING P.
           MOVE P TO BV.
       END METHOD SETB.
       METHOD-ID. SHOWB.
       PROCEDURE DIVISION.
           DISPLAY "B " BV.
           INVOKE SELF "WHO".
       END METHOD SHOWB.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "WHO P58GB".
       END METHOD WHO.
       END OBJECT.
       END CLASS P58GB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58GC INHERITS FROM P58GA P58GB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58GA
           CLASS P58GB.
       END CLASS P58GC.
      *>--- test
      *> id: pb6804_second_arm_overrides_new
      *> rules: [2002-GR-11.2.3-2, 2002-GR-11.6.3-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB6804 - the second arm of a diamond overrides the
      *> standard class BASE's NEW and FACTORYOBJECT and a method of a
      *> common superclass, each returning an ACTIVE-CLASS reference.
      *> P68D INHERITS FROM P68B P68C; P68B and P68C inherit P68A, which
      *> inherits BASE. A reference to P68C reaches a P68D object too.
      *> Each expected line is derived from the 2002 text:
      *> C-NEW / C OBJ - P68C's NEW (11.6.3 GR2: the override is the
      *>   method of P68C); its SUPER "NEW" ignores P68C's methods
      *>   (8.4.2.8.3 GR3), so BASE's NEW creates the object.
      *> C-ME / C2 OBJ - P68C's ME, which returns SELF.
      *> C-FO / F OBJ - P68C's FACTORYOBJECT; its SUPER reaches BASE's,
      *>   which returns P68C's factory, so NEW through F is P68C's NEW
      *>   again: C-NEW / C3 OBJ.
      *> B-NEW / D OBJ - P68D's NEW: 9.3.5 GRL2.2 inspects P68B, then
      *>   P68A and BASE (upward from P68B), then P68C, so P68B's NEW
      *>   is bound; its SUPER ignores P68B and P68D (8.4.2.8.3 GR3) and
      *>   finds BASE's NEW before P68C's, so nothing else displays.
      *> B-ME / D2 OBJ - P68D's ME through a P68C reference is P68B's.
      *> F2 OBJ - P68D's FACTORYOBJECT is BASE's (neither P68B nor P68A
      *>   overrides it, and BASE comes before P68C), so nothing
      *>   displays; F2 is P68D's factory, and NEW through it is P68B's
      *>   NEW: B-NEW / D3 OBJ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P68MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P68C
           CLASS P68D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE P68D.
       01 C USAGE OBJECT REFERENCE P68C.
       01 C2 USAGE OBJECT REFERENCE P68C.
       01 F USAGE OBJECT REFERENCE FACTORY OF P68C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P68C "NEW" RETURNING C.
           IF C = NULL DISPLAY "C NULL" ELSE DISPLAY "C OBJ".
           INVOKE C "ME" RETURNING C2.
           IF C2 = NULL DISPLAY "C2 NULL" ELSE DISPLAY "C2 OBJ".
           INVOKE C "FACTORYOBJECT" RETURNING F.
           IF F = NULL DISPLAY "F NULL" ELSE DISPLAY "F OBJ".
           INVOKE F "NEW" RETURNING C.
           IF C = NULL DISPLAY "C3 NULL" ELSE DISPLAY "C3 OBJ".
           INVOKE P68D "NEW" RETURNING D.
           IF D = NULL DISPLAY "D NULL" ELSE DISPLAY "D OBJ".
           SET C TO D.
           INVOKE C "ME" RETURNING C2.
           IF C2 = NULL DISPLAY "D2 NULL" ELSE DISPLAY "D2 OBJ".
           INVOKE C "FACTORYOBJECT" RETURNING F.
           IF F = NULL DISPLAY "F2 NULL" ELSE DISPLAY "F2 OBJ".
           INVOKE F "NEW" RETURNING C.
           IF C = NULL DISPLAY "D3 NULL" ELSE DISPLAY "D3 OBJ".
           GOBACK.
       END PROGRAM P68MAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. P68A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "A-ME".
           SET R TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS P68A.

       IDENTIFICATION DIVISION.
       CLASS-ID. P68B INHERITS FROM P68A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P68A.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. NEW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "B-NEW".
           INVOKE SUPER "NEW" RETURNING R.
       END METHOD NEW.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ME OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "B-ME".
           SET R TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS P68B.

       IDENTIFICATION DIVISION.
       CLASS-ID. P68C INHERITS FROM P68A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P68A.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. NEW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "C-NEW".
           INVOKE SUPER "NEW" RETURNING R.
       END METHOD NEW.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. FACTORYOBJECT OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "C-FO".
           INVOKE SUPER "FACTORYOBJECT" RETURNING R.
       END METHOD FACTORYOBJECT.
       METHOD-ID. ME OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "C-ME".
           SET R TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS P68C.

       IDENTIFICATION DIVISION.
       CLASS-ID. P68D INHERITS FROM P68B P68C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P68B
           CLASS P68C.
       END CLASS P68D.
      *>--- test
      *> id: g2002-gr-11-2-3-3-final-class-as-superclass
      *> rules: [2002-GR-11.2.3-3]
      *> portable: unverified
      *>---
      *> §2002:11.2.3 GR3 - "If the FINAL clause is specified, the class
      *> shall not be the superclass for any other class." REFUSED leg
      *> (beside the accepted g2002-gr-11-2-3-3-final-class-not-
      *> superclass): G2CLSB names the FINAL class G2CLFX in its
      *> INHERITS clause, which makes G2CLFX a superclass. The syntax
      *> rule that diagnoses it is §2002:11.2.2 SR5 "Class-name-2 shall
      *> not be the name of a class defined with the FINAL clause."
      *> Fails if the subclass is accepted.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CLFX IS FINAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "FX-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS G2CLFX.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CLSB INHERITS FROM G2CLFX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2CLFX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       PROCEDURE DIVISION.
           DISPLAY "SB-M2".
       END METHOD M2.
       END OBJECT.
       END CLASS G2CLSB.
      *>--- test
      *> id: g2002-gr-11-2-3-3-final-class-not-superclass
      *> rules: [2002-GR-11.2.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:11.2.3 GR3 - "If the FINAL clause is specified, the class
      *> shall not be the superclass for any other class." The rule
      *> restricts only the FINAL class's use AS A SUPERCLASS: a FINAL
      *> class may itself inherit, be instantiated and have its methods
      *> invoked. ACCEPTED leg: G2CLFN IS FINAL INHERITS FROM G2CLBS
      *> (a non-FINAL class), and no class names G2CLFN in an INHERITS
      *> clause. Expected, in order:
      *>   "BASE-HELLO"  - INVOKE O "HELLO": HELLO is defined only in
      *>                   G2CLBS and inherited by the FINAL class
      *>                   (§2002:11.2.3 GR2, inheritance per 9.3.9);
      *>   "FINAL-OWN"   - INVOKE O "OWN": the FINAL class's own method.
      *> Fails if FINAL is applied to the class's own inheritance (the
      *> FINAL class refused as a SUBclass) or a FINAL class cannot be
      *> instantiated. The refusal twin
      *> g2002-gr-11-2-3-3-final-class-as-superclass names a FINAL class
      *> in an INHERITS clause and must be refused.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CLBS INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
           DISPLAY "BASE-HELLO".
       END METHOD HELLO.
       END OBJECT.
       END CLASS G2CLBS.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2CLFN IS FINAL INHERITS FROM G2CLBS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2CLBS.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. OWN.
       PROCEDURE DIVISION.
           DISPLAY "FINAL-OWN".
       END METHOD OWN.
       END OBJECT.
       END CLASS G2CLFN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CL01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2CLFN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2CLFN.
       PROCEDURE DIVISION.
           INVOKE G2CLFN "NEW" RETURNING O.
           INVOKE O "HELLO".
           INVOKE O "OWN".
           GOBACK.
       END PROGRAM G2CL01.
      *>--- test
      *> id: pb5580-final-inherited-twice
      *> rules: [2002-SR-11.2.2-6, SR-11.3.3-6]
      *> portable: unverified
      *>---
      *> kb/Work PB5580 - 2002 11.2.2 SR6, first sentence: "If two or
      *> more different methods with the same name are inherited, none
      *> of them may be specified with the FINAL clause." P58FC inherits
      *> P58FA's M1 (FINAL) and P58FB's M1, two DIFFERENT methods of one
      *> name, so the class is refused (COBOL2791). The legal second
      *> sentence (one FINAL method reached through two intermediates)
      *> is the accepted pb5580_multiple_inheritance (A TAG FINAL).
       IDENTIFICATION DIVISION.
       CLASS-ID. P58FA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1 FINAL.
       PROCEDURE DIVISION.
           DISPLAY "A-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS P58FA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58FB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "B-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS P58FB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58FC INHERITS FROM P58FA P58FB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58FA
           CLASS P58FB.
       END CLASS P58FC.
      *>--- test
      *> id: pb5580-inherited-prototypes-conflict
      *> rules: [2002-SR-11.2.2-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5580 - 2002 11.2.2 SR7: "If a given method-name is
      *> inherited from more than one inherited class, then, if the
      *> prototypes for these methods are such that to define a method
      *> with the same interface as any one of them in this class would
      *> prevent this class from conforming to all the inherited
      *> classes, then a method with the same method-name shall be
      *> declared in this class." M1 RETURNING PIC X(4) (P58PA) and
      *> M1 RETURNING PIC 9(4) (P58PB): neither conforms to the other,
      *> and P58PC declares no M1, so the class is refused (COBOL2791).
       IDENTIFICATION DIVISION.
       CLASS-ID. P58PA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "AAAA" TO R.
       END METHOD M1.
       END OBJECT.
       END CLASS P58PA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58PB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE 7 TO R.
       END METHOD M1.
       END OBJECT.
       END CLASS P58PB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58PC INHERITS FROM P58PA P58PB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58PA
           CLASS P58PB.
       END CLASS P58PC.
