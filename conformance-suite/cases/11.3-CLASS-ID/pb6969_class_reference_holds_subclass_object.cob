      *>--- conformance-case
      *> id: pb6969_class_reference_holds_subclass_object
      *> rules: [GR-11.3.4-2, GR-13.18.60.4-22, 2014-GR-13.18.60.3-21,
      *>    2014-SR-8.10-T1.50, 2002-SR-14.8.35.2-12,
      *>    2014-SR-14.9.35.2-12, GR-14.8.3.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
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
      *> Between the last two, the FACTORY OF P6969C reference, which
      *> has no ONLY phrase, holds the factory object of the subclass
      *> P6969D (22 d 1 a). NEW of that factory object makes a P6969D
      *> object, which the object view AS P6969D needs: one more
      *> "C-SHOW".
      *> CO2 has the ONLY phrase as CO has, and the same class, so
      *> SET CO2 TO CO is a valid SET and CO2 runs SHOW too: another
      *> "C-SHOW", directly after "SAME-I". Fails if a reference with
      *> the ONLY phrase takes no other reference.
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
       01 CO2 USAGE OBJECT REFERENCE P6969C ONLY.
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
           SET CO2 TO CO
           INVOKE CO2 "SHOW"
           SET C TO CO
           INVOKE C "SHOW"
           SET F TO P6969C
           INVOKE F "NEW" RETURNING C
           INVOKE C "SHOW"
           SET F TO P6969D
           INVOKE F "NEW" RETURNING C
           SET D TO C AS P6969D
           INVOKE D "SHOW"
           INVOKE P6969C "NEW" RETURNING U
           INVOKE U "SHOW"
           STOP RUN.
       END PROGRAM P6969M.
