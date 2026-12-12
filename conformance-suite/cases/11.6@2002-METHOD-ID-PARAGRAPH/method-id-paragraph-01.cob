      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-gr-11-6-3-3-final-method-inherited
      *> rules: [2002-GR-11.6.3-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:11.6.3 GR3 - "The FINAL clause indicates that this method
      *> shall not be overridden in any subclasses." FINAL forbids the
      *> override only: the subclass still inherits the FINAL method,
      *> and a sibling method WITHOUT FINAL stays overridable
      *> (§2002:11.6.3 GR2 "The OVERRIDE phrase indicates that this
      *> method overrides the inherited method"). ACCEPTED leg: G2MFA
      *> defines M1 IS FINAL and M2; subclass G2MFB overrides M2 only.
      *> Through a G2MFB object, expected in order:
      *>   "A-M1"  - M1 is G2MFA's FINAL method, inherited, not
      *>             overridden;
      *>   "B-M2"  - M2 is overridden in G2MFB (no FINAL on G2MFA's M2).
      *> Fails if FINAL suppresses inheritance of M1, if the override of
      *> the non-FINAL M2 is refused or not bound, or if FINAL leaks to
      *> M2. The refusal twin g2002-gr-11-6-3-3-final-method-overridden
      *> overrides the FINAL M1 and must be refused.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MFA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1 IS FINAL.
       PROCEDURE DIVISION.
           DISPLAY "A-M1".
       END METHOD M1.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       PROCEDURE DIVISION.
           DISPLAY "A-M2".
       END METHOD M2.
       END OBJECT.
       END CLASS G2MFA.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MFB INHERITS FROM G2MFA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MFA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2 OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "B-M2".
       END METHOD M2.
       END OBJECT.
       END CLASS G2MFB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MF01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MFB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2MFB.
       PROCEDURE DIVISION.
           INVOKE G2MFB "NEW" RETURNING O.
           INVOKE O "M1".
           INVOKE O "M2".
           GOBACK.
       END PROGRAM G2MF01.
      *>--- test
      *> id: g2002-gr-11-6-3-3-final-method-overridden
      *> rules: [2002-GR-11.6.3-3]
      *> portable: unverified
      *>---
      *> §2002:11.6.3 GR3 - "The FINAL clause indicates that this method
      *> shall not be overridden in any subclasses." REFUSED leg (beside
      *> the accepted g2002-gr-11-6-3-3-final-method-inherited): G2MFD
      *> overrides G2MFC's FINAL method M1. The syntax rule that
      *> diagnoses it is §2002:11.6.2 SR3 "The method in the superclass
      *> shall not be defined with the FINAL clause." Fails if the
      *> override is accepted.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MFC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1 IS FINAL.
       PROCEDURE DIVISION.
           DISPLAY "C-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS G2MFC.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MFD INHERITS FROM G2MFC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MFC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1 OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "D-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS G2MFD.
      *>--- test
      *> id: g2002-gr-11-6-3-5-method-name-shadows-object
      *> rules: [2002-GR-11.6.3-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:11.6.3 GR5 - "If a given user-defined word is defined in
      *> the data division of this method definition and in the data
      *> division of the containing object definition, the use of that
      *> word in this method refers to the declaration in this method.
      *> The declaration in the containing object definition is
      *> inaccessible to this method." A method's data division holds
      *> local-storage and linkage (§2002:13.5.2 SR1; §2002:13.4.2 SR1
      *> bars working-storage in a method). The object G2SHCL declares
      *> W = "OBJ-W" and P = "OBJ-P" in its working-storage. Expected:
      *>   "S1:MTH-W" - SHADOW's local-storage W (VALUE "MTH-W") is the
      *>                W SHADOW refers to, not the object's;
      *>   "S2:NEW-W" - SHADOW moves "NEW-W" to W: its own W;
      *>   "T:ARG-P"  - TAKE's linkage P (USING P, the caller passes
      *>                "ARG-P") is the P TAKE refers to;
      *>   "O:OBJ-W"  - OBJW declares no W, so W is the object's, and
      *>                the object's W is unchanged by SHADOW's MOVE
      *>                (the object's declaration was inaccessible to
      *>                SHADOW);
      *>   "O:OBJ-P"  - likewise P is the object's, untouched by TAKE.
      *> Each S/T line fails if the object's declaration answers inside
      *> a method that declares the word; each O line fails if a
      *> method's declaration leaks to the object or a sibling method.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2SHCL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "OBJ-W".
       01 P PIC X(5) VALUE "OBJ-P".
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHADOW.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 W PIC X(5) VALUE "MTH-W".
       PROCEDURE DIVISION.
           DISPLAY "S1:" W.
           MOVE "NEW-W" TO W.
           DISPLAY "S2:" W.
       END METHOD SHADOW.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(5).
       PROCEDURE DIVISION USING P.
           DISPLAY "T:" P.
       END METHOD TAKE.
       IDENTIFICATION DIVISION.
       METHOD-ID. OBJW.
       PROCEDURE DIVISION.
           DISPLAY "O:" W.
           DISPLAY "O:" P.
       END METHOD OBJW.
       END OBJECT.
       END CLASS G2SHCL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SH01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2SHCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2SHCL.
       01 W-A PIC X(5) VALUE "ARG-P".
       PROCEDURE DIVISION.
           INVOKE G2SHCL "NEW" RETURNING O.
           INVOKE O "SHADOW".
           INVOKE O "TAKE" USING W-A.
           INVOKE O "OBJW".
           GOBACK.
       END PROGRAM G2SH01.
      *>--- test
      *> id: g2mid01_as_alphanumeric_national
      *> rules: [2002-SR-11.6.2-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR1 - 'Literal-1 shall be an alphanumeric literal
      *> or a national literal': METHOD-ID ALPHM AS an alphanumeric
      *> literal and NATM AS a national literal are both accepted; the
      *> class is instantiated and the program runs to its DISPLAY. Leg:
      *> a screen that rejects a national literal (or any AS literal)
      *> refuses the program. The methods are not INVOKEd, so the
      *> expectation does not depend on which name INVOKE resolves.
      *> Expected: METHOD-ID AS ACCEPTED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MID03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2MIDC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2MIDC "NEW" RETURNING O.
           DISPLAY "METHOD-ID AS ACCEPTED".
           GOBACK.
       END PROGRAM G2MID03.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ALPHM AS "G2ALPHEXT".
       PROCEDURE DIVISION.
           DISPLAY "ALPHANUMERIC AS".
       END METHOD ALPHM.
       IDENTIFICATION DIVISION.
       METHOD-ID. NATM AS N"G2NATEXT".
       PROCEDURE DIVISION.
           DISPLAY "NATIONAL AS".
       END METHOD NATM.
       END OBJECT.
       END CLASS G2MIDC.
      *>--- test
      *> id: g2mid02-as-figurative-zero
      *> rules: [2002-SR-11.6.2-1]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR1 - refused: literal-1 'shall not be a
      *> figurative constant'; METHOD-ID ALPHM AS ZERO writes the
      *> figurative constant ZERO as literal-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2M2X01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2M2XC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2M2XC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2M2XC "NEW" RETURNING O.
           DISPLAY "NOT REACHED".
           STOP RUN.
       END PROGRAM G2M2X01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2M2XC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ALPHM AS ZERO.
       PROCEDURE DIVISION.
           DISPLAY "ALPHANUMERIC AS".
       END METHOD ALPHM.
       IDENTIFICATION DIVISION.
       METHOD-ID. NATM AS N"G2NATEXT".
       PROCEDURE DIVISION.
           DISPLAY "NATIONAL AS".
       END METHOD NATM.
       END OBJECT.
       END CLASS G2M2XC.
      *>--- test
      *> id: g2mid03-as-figurative-all
      *> rules: [2002-SR-11.6.2-1]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR1 - refused: ALL "X" is a figurative constant
      *> (the ALL literal form), which literal-1 'shall not be'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2M3X01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2M3XC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2M3XC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2M3XC "NEW" RETURNING O.
           DISPLAY "NOT REACHED".
           STOP RUN.
       END PROGRAM G2M3X01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2M3XC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ALPHM AS ALL "X".
       PROCEDURE DIVISION.
           DISPLAY "ALPHANUMERIC AS".
       END METHOD ALPHM.
       IDENTIFICATION DIVISION.
       METHOD-ID. NATM AS N"G2NATEXT".
       PROCEDURE DIVISION.
           DISPLAY "NATIONAL AS".
       END METHOD NATM.
       END OBJECT.
       END CLASS G2M3XC.
      *>--- test
      *> id: g2mid04-as-numeric-literal
      *> rules: [2002-SR-11.6.2-1]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR1 - refused: 123 is a numeric literal, neither
      *> an alphanumeric literal nor a national literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2M4X01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2M4XC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2M4XC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE G2M4XC "NEW" RETURNING O.
           DISPLAY "NOT REACHED".
           STOP RUN.
       END PROGRAM G2M4X01.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2M4XC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ALPHM AS 123.
       PROCEDURE DIVISION.
           DISPLAY "ALPHANUMERIC AS".
       END METHOD ALPHM.
       IDENTIFICATION DIVISION.
       METHOD-ID. NATM AS N"G2NATEXT".
       PROCEDURE DIVISION.
           DISPLAY "NATIONAL AS".
       END METHOD NATM.
       END OBJECT.
       END CLASS G2M4XC.
      *>--- test
      *> id: g2mid01-override-same-name-superclass
      *> rules: [2002-SR-11.6.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR3 - "If the OVERRIDE phrase is specified, there
      *> shall be a method with the same name as the method declared by
      *> this method definition defined in a superclass. The method in
      *> the superclass shall not be defined with the FINAL clause."
      *> 2002 asks the NAME only (2023 asks the method resolution
      *> signature). Two legal OVERRIDEs, each naming a non-FINAL method
      *> of the direct superclass:
      *>  - G2MIDY's WHO OVERRIDE overrides G2MIDX's WHO, same interface;
      *>  - G2MIDA's GETR OVERRIDE overrides G2MIDB's GETR whose RETURNING
      *>    item is an OBJECT REFERENCE G2MIDX, with a RETURNING item of
      *>    the SUBCLASS G2MIDY: same name, a different but conforming
      *>    interface (§2002:9.3.7.1.2 rule 5c2, "the same class-name or
      *>    a subclass of that class-name"), so SR9 holds and SR3 holds.
      *> §2002:11.6.3 GR2 - "The OVERRIDE phrase indicates that this
      *> method overrides the inherited method." so a GETR invoked through
      *> a G2MIDB reference holding a G2MIDA runs G2MIDA's GETR (a G2MIDY,
      *> whose WHO says "I AM Y"); on a G2MIDB it runs G2MIDB's (a G2MIDX,
      *> "I AM X"). Fails if either OVERRIDE is refused (a signature-keyed
      *> SR3 refuses the covariant one) or if dispatch reaches the
      *> superclass body (line 1 "I AM X").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MID02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDB
           CLASS G2MIDA
           CLASS G2MIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OB USAGE OBJECT REFERENCE G2MIDB.
       01  RX USAGE OBJECT REFERENCE G2MIDX.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE G2MIDA "NEW" RETURNING OB.
           INVOKE OB "GETR" RETURNING RX.
           INVOKE RX "WHO".
           INVOKE G2MIDB "NEW" RETURNING OB.
           INVOKE OB "GETR" RETURNING RX.
           INVOKE RX "WHO".
           GOBACK.
       END PROGRAM G2MID02.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "I AM X".
       END METHOD WHO.
       END OBJECT.
       END CLASS G2MIDX.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDY INHERITS FROM G2MIDX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "I AM Y".
       END METHOD WHO.
       END OBJECT.
       END CLASS G2MIDY.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS G2MIDX.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE G2MIDX.
       PROCEDURE DIVISION RETURNING R.
           INVOKE G2MIDX "NEW" RETURNING R.
       END METHOD GETR.
       END OBJECT.
       END CLASS G2MIDB.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDA INHERITS FROM G2MIDB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDB
           CLASS G2MIDY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETR OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R USAGE OBJECT REFERENCE G2MIDY.
       PROCEDURE DIVISION RETURNING R.
           INVOKE G2MIDY "NEW" RETURNING R.
       END METHOD GETR.
       END OBJECT.
       END CLASS G2MIDA.
      *>--- test
      *> id: g2mid02-override-no-superclass-method
      *> rules: [2002-SR-11.6.2-3]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR3 - "If the OVERRIDE phrase is specified, there
      *> shall be a method with the same name as the method declared by
      *> this method definition defined in a superclass." G2MIDN's only
      *> superclass is BASE, which defines no method named ZZQ, so ZZQ
      *> OVERRIDE violates SR3 and nothing else (no PROPERTY, no FINAL,
      *> not a prototype; SR9 needs an inherited name). The refusal is
      *> expected on the METHOD-ID line.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ZZQ OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "ZZQ".
       END METHOD ZZQ.
       END OBJECT.
       END CLASS G2MIDN.
      *>--- test
      *> id: g2mid03-override-final-method
      *> rules: [2002-SR-11.6.2-3]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR3 - "The method in the superclass shall not be
      *> defined with the FINAL clause." G2MIDF's M is IS FINAL; its
      *> subclass G2MIDG declares M OVERRIDE with the same (empty)
      *> interface, so the first sentence of SR3 and SR9 hold and only
      *> the FINAL ban is violated. The refusal is expected on G2MIDG's
      *> METHOD-ID line.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDF INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M IS FINAL.
       PROCEDURE DIVISION.
           DISPLAY "F-M".
       END METHOD M.
       END OBJECT.
       END CLASS G2MIDF.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDG INHERITS FROM G2MIDF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDF.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "G-M".
       END METHOD M.
       END OBJECT.
       END CLASS G2MIDG.
      *>--- test
      *> id: g2mid04-same-name-no-override
      *> rules: [2002-SR-11.6.2-4]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR4a - "if this method definition is contained in a
      *> class definition, no inherited method shall have the same name
      *> as the method declared by this method definition". G2MIDD
      *> inherits M from G2MIDC and redeclares M with the SAME (empty)
      *> interface and no OVERRIDE: SR9 holds (identical interfaces
      *> conform), so SR4a is the only rule violated. The refusal is
      *> expected on G2MIDD's METHOD-ID line.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "C-M".
       END METHOD M.
       END OBJECT.
       END CLASS G2MIDC.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDD INHERITS FROM G2MIDC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDC.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "D-M".
       END METHOD M.
       END OBJECT.
       END CLASS G2MIDD.
      *>--- test
      *> id: g2mid05-same-name-other-parameters
      *> rules: [2002-SR-11.6.2-4]
      *> portable: unverified
      *>---
      *> §2002:11.6.2 SR4a - "no inherited method shall have the same name
      *> as the method declared by this method definition". 2002 keys on
      *> the NAME: G2MIDP's M takes one USING parameter where the
      *> inherited G2MIDO M takes none. Under 2023 (method resolution
      *> signature) that is a distinct method; under 2002 it is a
      *> same-name method without OVERRIDE and is refused. SR9 is broken
      *> as well (the interfaces do not conform, §2002:9.3.7.1.2 GR1);
      *> the refusal witnesses SR4a because its diagnostic is the SR4
      *> one. Expected on G2MIDP's METHOD-ID line.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDO INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "O-M".
       END METHOD M.
       END OBJECT.
       END CLASS G2MIDO.

       IDENTIFICATION DIVISION.
       CLASS-ID. G2MIDP INHERITS FROM G2MIDO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2MIDO.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X.
       PROCEDURE DIVISION USING P.
           DISPLAY "P-M " P.
       END METHOD M.
       END OBJECT.
       END CLASS G2MIDP.
