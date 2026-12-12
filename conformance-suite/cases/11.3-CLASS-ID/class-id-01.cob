      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1086_inherited_factory_data_is_distinct
      *> rules: [GR-11.3.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1086. ISO 1989:2023 11.3.4 general rule 2: "The
      *> INHERITS clause specifies the names of classes that are
      *> inherited by object-class-name-1 according to 9.3.9, Class
      *> inheritance" (cite.py --check 11.3.4 -> OK 2)). 9.3.9: "The
      *> inherited data definitions define data for every instance
      *> object of the subclass and for its factory object. ... Each
      *> factory object has its own copy of inherited data, distinct
      *> from the copy belonging to a factory object of an inherited
      *> class ... The inherited factory data is allocated
      *> independently from the factory data of the inherited class or
      *> classes and is initialized when the factory of the subclass
      *> is created" (cite.py --check 9.3.9 -> OK).
      *>
      *> DERIVATION. The factory of PB1086FB describes CNT PIC 9(3)
      *> VALUE 100 and the factory method BUMP that adds 1 to it. The
      *> class PB1086FS inherits it and defines nothing of its own, so
      *> its factory has its own CNT, initialized to 100 and changed
      *> only by the BUMPs invoked on PB1086FS. Two BUMPs on PB1086FB
      *> leave its CNT 102; one BUMP on PB1086FS leaves the subclass's
      *> CNT 101, and PB1086FB's stays 102.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1086FD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1086FB
           CLASS PB1086FS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB1086FB "BUMP"
           INVOKE PB1086FB "BUMP"
           INVOKE PB1086FS "BUMP"
           INVOKE PB1086FB "SHOW"
           INVOKE PB1086FS "SHOW"
           GOBACK.
       END PROGRAM PB1086FD.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1086FB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9(3) VALUE 100.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
           ADD 1 TO CNT.
       END METHOD BUMP.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "CNT=" CNT.
       END METHOD SHOW.
       END FACTORY.
       END CLASS PB1086FB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1086FS INHERITS FROM PB1086FB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1086FB.
       END CLASS PB1086FS.
      *>--- test
      *> id: pb1086_inherited_factory_file_is_distinct
      *> rules: [GR-11.3.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1086. ISO 1989:2023 11.3.4 general rule 2: the
      *> INHERITS clause specifies the classes inherited "according to
      *> 9.3.9, Class inheritance" (cite.py --check 11.3.4 -> OK 2)).
      *> 9.3.9: "Each factory object has its own copy of inherited
      *> data, distinct from the copy belonging to a factory object of
      *> an inherited class" and "The subclass inherits all the file
      *> definitions in the same way as the data definitions"
      *> (cite.py --check 9.3.9 -> OK, both).
      *>
      *> DERIVATION. The factory of PB1086GB describes the file FF,
      *> assigned to the name in its factory item FNAME, and the
      *> factory methods SETN, OPN, WRT, CLS and RDB. The class
      *> PB1086GS inherits it and defines nothing, so its factory has
      *> its own copy of FNAME and its own file connector FF. The
      *> program names a different file for each factory, opens both
      *> (neither connector is open, so each OPEN OUTPUT succeeds:
      *> status 00 twice), writes one record to each, closes both
      *> (00 twice: each connector was open) and reads each file back,
      *> so each factory finds only the record it wrote. Were the
      *> connector shared, the second OPEN would find it already open.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1086GD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1086GB
           CLASS PB1086GS.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE PB1086GB "SETN" USING "pb1086gb.dat"
           INVOKE PB1086GS "SETN" USING "pb1086gs.dat"
           INVOKE PB1086GB "OPN"
           INVOKE PB1086GS "OPN"
           INVOKE PB1086GB "WRT" USING "BASE-REC"
           INVOKE PB1086GS "WRT" USING "SUB-REC"
           INVOKE PB1086GB "CLS"
           INVOKE PB1086GS "CLS"
           INVOKE PB1086GB "RDB"
           INVOKE PB1086GS "RDB"
           GOBACK.
       END PROGRAM PB1086GD.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1086GB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FF ASSIGN USING FNAME
               FILE STATUS IS FFS.
       DATA DIVISION.
       FILE SECTION.
       FD FF.
       01 FREC PIC X(10).
       WORKING-STORAGE SECTION.
       01 FNAME PIC X(40).
       01 FFS PIC XX.
       PROCEDURE DIVISION.
       METHOD-ID. SETN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 NM PIC X(12).
       PROCEDURE DIVISION USING NM.
           MOVE NM TO FNAME.
       END METHOD SETN.
       METHOD-ID. OPN.
       PROCEDURE DIVISION.
           OPEN OUTPUT FF
           DISPLAY "OPEN " FFS.
       END METHOD OPN.
       METHOD-ID. WRT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TXT PIC X(10).
       PROCEDURE DIVISION USING TXT.
           MOVE TXT TO FREC
           WRITE FREC
           DISPLAY "WRITE " FFS.
       END METHOD WRT.
       METHOD-ID. CLS.
       PROCEDURE DIVISION.
           CLOSE FF
           DISPLAY "CLOSE " FFS.
       END METHOD CLS.
       METHOD-ID. RDB.
       PROCEDURE DIVISION.
           OPEN INPUT FF
           READ FF
           DISPLAY "READ " FFS " " FREC
           CLOSE FF.
       END METHOD RDB.
       END FACTORY.
       END CLASS PB1086GB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1086GS INHERITS FROM PB1086GB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1086GB.
       END CLASS PB1086GS.
      *>--- test
      *> id: pb6969_class_reference_holds_subclass_object
      *> rules: [GR-11.3.4-2, GR-13.18.60.4-22]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6969. ISO 1989:2023 13.18.60.4 general rule 22 d):
      *> "If object-class-name-1 is specified, the object referenced by
      *> this data item shall be an object of object-class-name-1 or of
      *> a subclass of object-class-name-1" (cite.py --check
      *> 13.18.60.4 GR22d -> OK); 22 b): a universal object reference's
      *> "content may be a reference to any object"; 22 c): "If
      *> interface-name-1 is specified, the object referenced by this
      *> data item shall implement interface-1". 11.3.4 GR2: "The
      *> INHERITS clause specifies the names of classes that are
      *> inherited by object-class-name-1 according to 9.3.9, Class
      *> inheritance" (cite.py --check 11.3.4 GR2 -> OK).
      *>
      *> DERIVATION. A class that is not FINAL is referenced through
      *> its class interfaces (docs/OO_DESIGN.md, "A copy of an
      *> imported class"), so every crossing between a class-typed, an
      *> interface-typed and a universal reference is exercised:
      *> P6969C implements P6969I; P6969D inherits P6969C and adds
      *> nothing. A P6969D object is held in a P6969C reference (22 d),
      *> an interface reference (22 c, P6969C's IMPLEMENTS inherited)
      *> and a universal one (22 b); each is passed to a method whose
      *> formal is interface-typed (TAKEI) or universal (TAKEU), and
      *> SHOW runs P6969C's method: three lines "C-SHOW". ME returns
      *> SELF through an ACTIVE-CLASS returning item, the same object:
      *> "SAME-D". The universal and interface references hold the
      *> object C holds: "SAME-U", "SAME-I". A P6969C object made
      *> through an ONLY reference, through a FACTORY OF reference and
      *> into a universal reference each runs SHOW: three "C-SHOW".
       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6969I.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       END METHOD SHOW.
       END INTERFACE P6969I.
       IDENTIFICATION DIVISION.
       CLASS-ID. P6969C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE P6969I.
       OBJECT. IMPLEMENTS P6969I.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "C-SHOW".
       END METHOD SHOW.
       METHOD-ID. TAKEI.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE P6969I.
       PROCEDURE DIVISION USING X.
           INVOKE X "SHOW".
       END METHOD TAKEI.
       METHOD-ID. TAKEU.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION USING X.
           INVOKE X "SHOW".
       END METHOD TAKEU.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS P6969C.
       IDENTIFICATION DIVISION.
       CLASS-ID. P6969D INHERITS FROM P6969C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6969C.
       END CLASS P6969D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6969M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6969C
           CLASS P6969D
           INTERFACE P6969I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 C USAGE OBJECT REFERENCE P6969C.
       01 C2 USAGE OBJECT REFERENCE P6969C.
       01 D USAGE OBJECT REFERENCE P6969D.
       01 I USAGE OBJECT REFERENCE P6969I.
       01 U USAGE OBJECT REFERENCE.
       01 CO USAGE OBJECT REFERENCE P6969C ONLY.
       01 F USAGE OBJECT REFERENCE FACTORY OF P6969C.
       PROCEDURE DIVISION.
           INVOKE P6969D "NEW" RETURNING D
           SET C TO D
           SET I TO C
           SET U TO C
           INVOKE C "TAKEI" USING BY CONTENT C
           INVOKE C "TAKEU" USING BY CONTENT C
           INVOKE C "TAKEI" USING BY CONTENT D
           INVOKE C "ME" RETURNING C2
           IF C2 = D DISPLAY "SAME-D" END-IF
           IF U = C DISPLAY "SAME-U" END-IF
           IF I = C DISPLAY "SAME-I" END-IF
           INVOKE P6969C "NEW" RETURNING CO
           SET C TO CO
           INVOKE C "SHOW"
           SET F TO P6969C
           INVOKE F "NEW" RETURNING C
           INVOKE C "SHOW"
           INVOKE P6969C "NEW" RETURNING U
           INVOKE U "SHOW"
           GOBACK.
       END PROGRAM P6969M.
      *>--- test
      *> id: oo-inherits-diamond
      *> rules: [GR-11.3.4-4, GR-11.3.4-2, SR-11.3.3-6, SR-8.4.3.8.3-4, GR-8.4.3.8.4-4, FMT-11.3.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:11.3.4 GR4's OWN subject, the DIAMOND (kb/Work PB5580): "If the same class is inherited more than
      *> once, then only one copy of the data for that class is added to object-class-name-1." DIAMD INHERITS FROM
      *> DIAMB DIAMC, and both inherit DIAMA, so DIAMD inherits DIAMA twice, indirectly (the rule's NOTE).
      *> Expected, each line from the standard:
      *>   "B SEES X1"   - SETV stores into DIAMA's V; DIAMB's SHOWB reads it through SELF "GETV". GR2 with §2023:9.3.9:
      *>                   the subclass has all the methods and data of the inherited classes.
      *>   "C SEES X1"   - DIAMC's SHOWC reads V through SELF too: ONE copy of DIAMA's data (GR4), so the value DIAMB's
      *>                   path set is the value DIAMC's path reads. Two copies would print spaces here.
      *>   "A-M1-FINAL"  - DIAMA's M1 is FINAL and reaches DIAMD through DIAMB and through DIAMC; §2023:11.3.3 SR6,
      *>                   second sentence: "it may be specified with the FINAL clause".
      *>   "C WHO DIAMC" - "DIAMC OF SUPER" (SR4: DIAMC is in the INHERITS clause) searches only DIAMC's methods
      *>                   (§2023:8.4.3.8.4 GR4); WHO is defined by the second superclass alone, so a search that
      *>                   did not reach DIAMC's definitions finds no method (EC-OO-METHOD) instead.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIAMMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DIAMD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE DIAMD.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE DIAMD "NEW" RETURNING D.
           INVOKE D "SETV" USING "X1".
           INVOKE D "SHOWB".
           INVOKE D "SHOWC".
           INVOKE D "M1".
           INVOKE D "ASKC".
           GOBACK.
       END PROGRAM DIAMMAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. DIAMA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(2).
       PROCEDURE DIVISION.
       METHOD-ID. SETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(2).
       PROCEDURE DIVISION USING P.
           MOVE P TO V.
       END METHOD SETV.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE V TO R.
       END METHOD GETV.
       METHOD-ID. M1 FINAL.
       PROCEDURE DIVISION.
           DISPLAY "A-M1-FINAL".
       END METHOD M1.
       END OBJECT.
       END CLASS DIAMA.

       IDENTIFICATION DIVISION.
       CLASS-ID. DIAMB INHERITS FROM DIAMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DIAMA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWB.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
           INVOKE SELF "GETV" RETURNING T.
           DISPLAY "B SEES " T.
       END METHOD SHOWB.
       END OBJECT.
       END CLASS DIAMB.

       IDENTIFICATION DIVISION.
       CLASS-ID. DIAMC INHERITS FROM DIAMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DIAMA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SHOWC.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 T PIC X(2).
       PROCEDURE DIVISION.
           INVOKE SELF "GETV" RETURNING T.
           DISPLAY "C SEES " T.
       END METHOD SHOWC.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "C WHO DIAMC".
       END METHOD WHO.
       END OBJECT.
       END CLASS DIAMC.

       IDENTIFICATION DIVISION.
       CLASS-ID. DIAMD INHERITS FROM DIAMB DIAMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS DIAMB
           CLASS DIAMC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ASKC.
       PROCEDURE DIVISION.
           INVOKE DIAMC OF SUPER "WHO".
       END METHOD ASKC.
       END OBJECT.
       END CLASS DIAMD.
      *>--- test
      *> id: pb2937-skeleton-only-receiver
      *> rules: [GR-11.3.4-6]
      *> portable: unverified
      *>---
      *> kb/Work PB2937 - a SET between two references described with
      *> the same parameter-name is asked of the UNEXPANDED definition:
      *> both name one class, whatever the actual is (9.3.8.2.4, cite.py
      *> OK), so what does not turn on which class it is has one answer
      *> in every expansion. ONE is described "T ONLY" and X is "T", and
      *> 14.9.39.3 SR12 a)1. (cite.py OK) requires an ONLY receiver's
      *> sender to be described with the ONLY phrase: COBOL0867.
       IDENTIFICATION DIVISION.
       CLASS-ID. NSKONLY USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ONE USAGE OBJECT REFERENCE T ONLY.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING X.
           SET ONE TO X.
       END METHOD PUT.
       END OBJECT.
       END CLASS NSKONLY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NSKONLYM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM NSKONLYM.
      *>--- test
      *> id: pb6237-parameter-name-as-index-name
      *> rules: [GR-11.3.4-6]
      *> portable: unverified
      *>---
      *> kb/Work PB6237 - ISO/IEC 1989:2023 section 11.3.4 GR6:
      *> "Parameter-name-1 may be specified within this class
      *> definition only where an object-class-name or an
      *> interface-name is permitted."
      *>   cite.py: OK  11.3.4 GR6  (General rules)
      *> An index-name (the INDEXED BY phrase of the OCCURS clause) is
      *> declared there, where no object-class-name is permitted.  T is
      *> the parameter-name of P6237 and also the index-name of TBL, so
      *> every expansion would rename the index to its actual.  The
      *> definition is refused at the INDEXED BY word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6237M.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6237M.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6237 USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 E PIC X OCCURS 3 INDEXED BY T.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS P6237.
      *>--- test
      *> id: pb1086-inherits-class-not-in-repository
      *> rules: [SR-11.3.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1086. ISO 1989:2023 11.3.3 syntax rule 2: "Object-
      *> class-name-2 shall be the name of a class specified in the
      *> REPOSITORY paragraph of this source element" (cite.py --check
      *> 11.3.3 -> OK 2)). The class PB1086BA is defined by this very
      *> compilation group, but the REPOSITORY paragraph of PB1086BD
      *> does not specify it, so the INHERITS clause names a class the
      *> rule does not allow: refused with COBOL0821
      *> (wiseowl/diagnostics/pb1086-inherits-class-not-in-repository.json).
      *> The positive twin is 9.3.6-Method-invocation/oo_inherit, whose
      *> subclass specifies its superclass in its REPOSITORY paragraph.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1086BA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB1086BA.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1086BD INHERITS FROM PB1086BA.
       END CLASS PB1086BD.
      *>--- test
      *> id: l1-class-id-inherits-cycle-direct
      *> rules: [SR-11.3.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:11.3.3 SR4 — object-class-name-2 shall not inherit from
      *> object-class-name-1 DIRECTLY.
      *>   cite.py --check 11.3.3 "Object-class-name-2 shall not inherit
      *>     from object-class-name-1 directly or indirectly." -> OK 4)
      *>   cite.py --check 11.3.3 "Object-class-name-2 shall be the name
      *>     of a class specified in the REPOSITORY paragraph of this
      *>     source element." -> OK 2)
      *> L1CYA INHERITS FROM L1CYB, and L1CYB INHERITS FROM L1CYA. For
      *> L1CYA's CLASS-ID, object-class-name-1 is L1CYA and
      *> object-class-name-2 is L1CYB, which inherits from L1CYA
      *> directly - SR4 is violated (and symmetrically for L1CYB). SR2
      *> is satisfied (each base is in its REPOSITORY) and SR3 is
      *> satisfied (neither class names itself), so SR4 is the only
      *> ground for rejection.
      *> The .err holds the rule the cycle arm names: COBOL2791 is
      *> shared by the SR3, SR4 and SR7 arms (kb/Work PB1505), and its
      *> message ends with the rule it caught.
      *> Reject-at names 2002 onward: class definitions are COBOL-2002.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1CYA INHERITS FROM L1CYB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1CYB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK-A.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A".
       END METHOD SPEAK-A.
       END OBJECT.
       END CLASS L1CYA.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1CYB INHERITS FROM L1CYA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1CYA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK-B.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "B".
       END METHOD SPEAK-B.
       END OBJECT.
       END CLASS L1CYB.
      *>--- test
      *> id: pb1505_final_method_through_intermediates
      *> rules: [SR-11.3.3-6]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1505 -- ISO 11.3.3 SR6, second sentence: "If the same
      *> method is inherited from one superclass through two or more
      *> intermediate superclasses, it may be specified with the FINAL
      *> clause."  PB1505W defines M1 FINAL; PB1505Z inherits it through
      *> the intermediates PB1505X and PB1505Y, which is legal.  (The
      *> first sentence concerns two DIFFERENT same-named methods
      *> inherited together, which only multiple class inheritance can
      *> produce -- pb5580-final-inherited-twice, kb/Work PB5580.)
      *> Expected: INVOKE Z "M1" runs PB1505W's M1 (9.3.9: the subclass
      *> has all the methods of the inherited classes) -> W-M1-FINAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1505M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1505Z.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z USAGE OBJECT REFERENCE PB1505Z.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1505Z "NEW" RETURNING Z.
           INVOKE Z "M1".
           GOBACK.
       END PROGRAM PB1505M.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1505W INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1 FINAL.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "W-M1-FINAL".
       END METHOD M1.
       END OBJECT.
       END CLASS PB1505W.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1505X INHERITS FROM PB1505W.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1505W.
       END CLASS PB1505X.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1505Y INHERITS FROM PB1505X.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1505X.
       END CLASS PB1505Y.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1505Z INHERITS FROM PB1505Y.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1505Y.
       END CLASS PB1505Z.
