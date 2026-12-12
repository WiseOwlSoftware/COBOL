*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1051-implements-by-reference-vs-prototype-by-value
*> rules: [GR-9.3.8.2.3-1, SR-11.8.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1051 -- ISO 9.3.8.2.3 rule 1 (cite.py --check 9.3.8.2.3 "The number of parameters are
      *> the same, with consistent BY REFERENCE and BY VALUE specifications" -> OK 9.3.8.2.3 1)):
      *> the prototype's formal is BY VALUE and the implementation's is BY REFERENCE, so the class does not conform
      *> to the interface (COBOL0841, ISO 11.8.3 SR2 / 9.3.11).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IBVN7.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING BY VALUE A.
       END METHOD M.
       END INTERFACE IBVN7.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN7 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IBVN7.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IBVN7.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING BY REFERENCE A.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBVN7.
*>--- test
*> id: pb1112_active_class_override
*> rules: [GR-9.3.8.2.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1112 (override leg) -- an OVERRIDE of a method with an
      *> ACTIVE-CLASS formal, written in the subclass with the identical
      *> ACTIVE-CLASS formal.
      *> ISO 11.7.3 SR3 (cite.py --check 11.7.3 "If the OVERRIDE phrase is
      *> specified, there shall be a method with the same method
      *> resolution signature" -> OK 11.7.3 3)) holds the override to
      *> 9.3.8.2.3, whose rule 2 d) (cite.py --check 9.3.8.2.3 "If the
      *> parameter in interface-2 is described with the ACTIVE-CLASS
      *> phrase, the corresponding parameter in interface-1 is described
      *> with the ACTIVE-CLASS phrase" -> OK 9.3.8.2.3 2) d)) asks only
      *> for ACTIVE-CLASS on both sides with the same FACTORY presence:
      *> the CONTAINING class (AO2A here, BO2A there) is no part of the
      *> description (13.18.60.4 GR22 e) binds it at activation).
      *> B is described BO2A ONLY and the method is invoked with B
      *> (14.8.2.3.2 rule 4 b)): BO2A's override runs, so B-M; A is the
      *> same shape over AO2A, so A-M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1112O.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS AO2A
           CLASS BO2A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE BO2A ONLY.
       01 A USAGE OBJECT REFERENCE AO2A ONLY.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE BO2A "NEW" RETURNING B.
           INVOKE B "M" USING B.
           INVOKE AO2A "NEW" RETURNING A.
           INVOKE A "M" USING A.
           GOBACK.
       END PROGRAM PB1112O.

       IDENTIFICATION DIVISION.
       CLASS-ID. AO2A INHERITS FROM BASE.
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
       01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING X.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS AO2A.

       IDENTIFICATION DIVISION.
       CLASS-ID. BO2A INHERITS FROM AO2A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS AO2A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING X.
           DISPLAY "B-M".
       END METHOD M.
       END OBJECT.
       END CLASS BO2A.
*>--- test
*> id: pb1497_active_class_inherited_method
*> rules: [GR-9.3.8.2.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1497 (sibling sweep) -- an ACTIVE-CLASS formal of an
      *> INHERITED method, invoked on an instance of the SUBCLASS.
      *> ISO 14.8.2.3.2 rule 4 b) (cite.py --check 14.8.2.3.2 "an object
      *> reference described with an object-class-name and the ONLY
      *> phrase" -> OK 14.8.2.3.2 4)): Y is described DAC1 ONLY and the
      *> method is invoked with Y, so the argument conforms; 13.18.60.4
      *> GR22 e) (cite.py --check 13.18.60.4 "the object referenced by
      *> this data item shall be of the same class as the object that was
      *> used to invoke the method" -> OK 13.18.60.4 22)) makes the
      *> formal a DAC1 object although M is declared in CAC1: the formal
      *> is the ACTIVATION's class, not the declaring class. Before this
      *> the generated call passed a DAC1 field to a CAC1 ref parameter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1497S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CAC1
           CLASS DAC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y USAGE OBJECT REFERENCE DAC1 ONLY.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE DAC1 "NEW" RETURNING Y.
           INVOKE Y "M" USING Y.
           GOBACK.
       END PROGRAM PB1497S.

       IDENTIFICATION DIVISION.
       CLASS-ID. CAC1 INHERITS FROM BASE.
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
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING A.
           DISPLAY "IN-M".
       END METHOD M.
       END OBJECT.
       END CLASS CAC1.

       IDENTIFICATION DIVISION.
       CLASS-ID. DAC1 INHERITS FROM CAC1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CAC1.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS DAC1.
*>--- test
*> id: pb1497_interface_active_class_prototype
*> rules: [GR-9.3.8.2.3-2, GR-9.3.8.2.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1497 -- an ACTIVE-CLASS formal and an ACTIVE-CLASS
      *> returning item in an INTERFACE method prototype's LINKAGE SECTION.
      *> ISO 13.18.60.3 SR16 (cite.py --check 13.18.60.3 "The ACTIVE-CLASS
      *> phrase may be specified only in a factory definition, an instance
      *> definition, or the linkage or local-storage section of a method
      *> definition" -> OK 13.18.60.3 16)) and 10.6.1 NOTE (a
      *> method-definition in an interface-definition defines a method
      *> prototype -> OK 10.6.1): the prototype IS a method definition, so
      *> its linkage section may carry ACTIVE-CLASS.
      *> ISO 9.3.8.2.3 rule 2 d) (cite.py --check 9.3.8.2.3 "If the
      *> parameter in interface-2 is described with the ACTIVE-CLASS
      *> phrase, the corresponding parameter in interface-1 is described
      *> with the ACTIVE-CLASS phrase" -> OK 9.3.8.2.3 2) d)) and rule 5 d)
      *> (cite.py --check 9.3.8.2.3 "If the returning item in interface-2
      *> is described with the ACTIVE-CLASS phrase, the corresponding
      *> returning item in interface-1 is described with the ACTIVE-CLASS
      *> phrase" -> OK 9.3.8.2.3 5) d)): the class CR1497 implements
      *> IR1497 with the same ACTIVE-CLASS formal and returning item, so
      *> it conforms (the containing class is no part of the description).
      *> ISO 14.8.2.3.2 rule 4 b) (-> OK 14.8.2.3.2 4)): X is described
      *> CR1497 ONLY and the method is invoked with X, so the argument
      *> conforms. M displays IN-M, then SETs its ACTIVE-CLASS formal to
      *> SELF (14.9.39.3 SR14); ME returns SELF through its ACTIVE-CLASS
      *> returning item into Y (14.8.3.3 rule 2 b)1.: an ONLY description
      *> of the invoking class), and M runs again through Y.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1497D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CR1497.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE CR1497 ONLY.
       01 Y USAGE OBJECT REFERENCE CR1497 ONLY.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CR1497 "NEW" RETURNING X.
           INVOKE X "M" USING X.
           INVOKE X "M" USING X.
           INVOKE X "ME" RETURNING Y.
           INVOKE Y "M" USING Y.
           GOBACK.
       END PROGRAM PB1497D.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IR1497.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING A.
       END METHOD M.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
       END METHOD ME.
       END INTERFACE IR1497.

       IDENTIFICATION DIVISION.
       CLASS-ID. CR1497 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IR1497.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IR1497.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING A.
           DISPLAY "IN-M".
           SET A TO SELF.
       END METHOD M.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS CR1497.
*>--- test
*> id: oo_interface_covariant
*> rules: [GR-9.3.8.2.3-5]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOIF3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CANI3
           CLASS CDOG3
           CLASS CFAC3
           INTERFACE IMKR3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE OBJECT REFERENCE IMKR3.
       01 A USAGE OBJECT REFERENCE CANI3.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CFAC3 "NEW" RETURNING M.
           INVOKE M "MAKE" RETURNING A.
           INVOKE A "SPEAK".
           GOBACK.
       END PROGRAM OOIF3.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IMKR3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CANI3.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R USAGE OBJECT REFERENCE CANI3.
       PROCEDURE DIVISION RETURNING LK-R.
       END METHOD MAKE.
       END INTERFACE IMKR3.

       IDENTIFICATION DIVISION.
       CLASS-ID. CANI3 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "GENERIC".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS CANI3.

       IDENTIFICATION DIVISION.
       CLASS-ID. CDOG3 INHERITS FROM CANI3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CANI3.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WOOF".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS CDOG3.

       IDENTIFICATION DIVISION.
       CLASS-ID. CFAC3 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS CDOG3
           INTERFACE IMKR3.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IMKR3.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-D USAGE OBJECT REFERENCE CDOG3.
       PROCEDURE DIVISION RETURNING LK-D.
       MAIN.
           INVOKE CDOG3 "NEW" RETURNING LK-D.
       END METHOD MAKE.
       END OBJECT.
       END CLASS CFAC3.
*>--- test
*> id: pb1498-returning-circularity-direct
*> rules: [GR-9.3.8.2.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1498 - ISO 9.3.8.2.3: "If the description of the
      *> returning item of a method in interface-1 directly or indirectly
      *> references interface-2, the description of the returning item of
      *> the corresponding method in interface-2 shall not directly or
      *> indirectly reference interface-1." Interface-1 is CCIRC's (the
      *> implementing class), interface-2 is ICIRC. CCIRC's M returns a
      *> CCIRC, which IMPLEMENTS ICIRC - it reaches interface-2; ICIRC's M
      *> returns a CCIRC - it references interface-1 directly. "Indirectly"
      *> is the transitive closure (owner decision kb/Work R63), so CCIRC
      *> does not conform to ICIRC: COBOL0841. (Before the fix nothing
      *> examined the sentence and the program ran.)
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICIRC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS CCIRC.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE CCIRC.
       PROCEDURE DIVISION RETURNING R.
       END METHOD M.
       END INTERFACE ICIRC.
       IDENTIFICATION DIVISION.
       CLASS-ID. CCIRC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS CCIRC INTERFACE ICIRC.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS ICIRC.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE CCIRC.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS CCIRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1498D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS CCIRC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CCIRC.
       PROCEDURE DIVISION.
           INVOKE CCIRC "NEW" RETURNING O
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1498D.
*>--- test
*> id: pb1498-returning-circularity-indirect
*> rules: [GR-9.3.8.2.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1498 - ISO 9.3.8.2.3's closing sentence, reached
      *> INDIRECTLY through a third interface (owner decision kb/Work R63:
      *> the transitive closure over returning-item object references
      *> and a class's IMPLEMENTS). Interface-1 is CIND's (the implementing
      *> class), interface-2 is IIND. CIND's M returns an IHOP; IHOP's
      *> H returns a CIND, which IMPLEMENTS IIND - interface-2 is reached.
      *> IIND's M returns an IHOP, whose H returns a CIND - interface-1 is
      *> reached. Neither M names the other interface itself, and the pair
      *> still does not conform: COBOL0841.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IHOP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS CIND.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. H.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE CIND.
       PROCEDURE DIVISION RETURNING R.
       END METHOD H.
       END INTERFACE IHOP.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IIND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. INTERFACE IHOP.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE IHOP.
       PROCEDURE DIVISION RETURNING R.
       END METHOD M.
       END INTERFACE IIND.
       IDENTIFICATION DIVISION.
       CLASS-ID. CIND INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS CIND INTERFACE IIND
           INTERFACE IHOP.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IIND.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE IHOP.
       PROCEDURE DIVISION RETURNING R.
           SET R TO NULL
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS CIND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1498X.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS CIND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CIND.
       PROCEDURE DIVISION.
           INVOKE CIND "NEW" RETURNING O
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM PB1498X.
*>--- test
*> id: pb1498_self_referencing_returning
*> rules: [GR-9.3.8.2.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1498 - ISO 9.3.8.2.3: "If the description of the
      *> returning item of a method in interface-1 directly or indirectly
      *> references interface-2, the description of the returning item of
      *> the corresponding method in interface-2 shall not directly or
      *> indirectly reference interface-1." The sentence is about two
      *> DISTINCT interfaces ("If two interfaces are of the same interface,
      *> they conform to each other"), so a returning item that references
      *> its OWN class or interface is legal (owner decision kb/Work R63:
      *> self-references are exempt). Both pairs below conform:
      *>  1) SUBNODE's NEXT overrides NODE's NEXT; both return a NODE. The
      *>     override's returning item references NODE (interface-2), but
      *>     NODE's returning item reaches only NODE, never SUBNODE.
      *>  2) CNODE implements INODE, whose NEXT returns an INODE. CNODE's
      *>     NEXT references INODE (interface-2); INODE's reaches only INODE.
      *> EXPECTED: compiles; the overriding NEXT runs (S-NEXT), the
      *> implementing NEXT runs through the interface-typed reference
      *> (C-NEXT).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1498I.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. NEXT-ONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB1498I.
       PROCEDURE DIVISION RETURNING R.
       END METHOD NEXT-ONE.
       END INTERFACE PB1498I.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1498N INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS PB1498N.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. NEXT-ONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB1498N.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "N-NEXT"
           SET R TO SELF
           GOBACK.
       END METHOD NEXT-ONE.
       END OBJECT.
       END CLASS PB1498N.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1498S INHERITS FROM PB1498N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS PB1498N CLASS PB1498S.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. NEXT-ONE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB1498N.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "S-NEXT"
           SET R TO SELF
           GOBACK.
       END METHOD NEXT-ONE.
       END OBJECT.
       END CLASS PB1498S.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1498C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS BASE CLASS PB1498C INTERFACE PB1498I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB1498I.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. NEXT-ONE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE PB1498I.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "C-NEXT"
           SET R TO SELF
           GOBACK.
       END METHOD NEXT-ONE.
       END OBJECT.
       END CLASS PB1498C.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1498R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY. CLASS PB1498N CLASS PB1498S CLASS PB1498C
           INTERFACE PB1498I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N USAGE OBJECT REFERENCE PB1498N.
       01 N2 USAGE OBJECT REFERENCE PB1498N.
       01 S USAGE OBJECT REFERENCE PB1498S.
       01 I USAGE OBJECT REFERENCE PB1498I.
       01 I2 USAGE OBJECT REFERENCE PB1498I.
       01 C USAGE OBJECT REFERENCE PB1498C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1498S "NEW" RETURNING S
           SET N TO S
           INVOKE N "NEXT-ONE" RETURNING N2
           INVOKE PB1498C "NEW" RETURNING C
           SET I TO C
           INVOKE I "NEXT-ONE" RETURNING I2
           GOBACK.
       END PROGRAM PB1498R.
*>--- test
*> id: pb1499_interface_return_covariance
*> rules: [GR-9.3.8.2.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1499 -- ISO 9.3.8.2.3 rule 5 a) (cite.py --check 9.3.8.2.3 "If the returning item in interface-2 is
      *> a universal object reference, the corresponding returning item in interface-1 is an object reference" ->
      *> OK 9.3.8.2.3 5) a)): where interface-2's RETURNING item is universal, interface-1's may be ANY object
      *> reference -- universal, class-typed, INTERFACE-typed or ACTIVE-CLASS.  Interface-1 is a class implementing
      *> interface-2's prototype (11.8.4 / 9.3.11) AND a method overriding the overridden one (11.7.3 SR9, cite.py
      *> --check 11.7.3 "the rules of conformance according to 9.3.8.2.3" -> OK 11.7.3 9)), so both paths are
      *> exercised for every kind: C1..C4 IMPLEMENT the IJ prototype GETIT, O1..O4 (and O5 under O3) OVERRIDE
      *> B's MAKE.  The result is invoked in every case, so the output is the returned object's own SHOW: K-SHOW for
      *> the KCV object every other leg builds, C4-SHOW / O4-SHOW where the ACTIVE-CLASS leg returns SELF.
      *> The INTERFACE-typed legs (C3, O3, O5) were a backend compile error before PB1499 (CS0266 in the covariant
      *> adapter, CS0508 on the override): the C# type of an interface-typed reference does not convert to the
      *> universal class type without a cast.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1499RC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C1CV CLASS C2CV CLASS C3CV CLASS C4CV
           CLASS BCV
           CLASS O1CV CLASS O2CV CLASS O3CV CLASS O4CV CLASS O5CV
           INTERFACE IJCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC1 USAGE OBJECT REFERENCE C1CV.
       01 OC2 USAGE OBJECT REFERENCE C2CV.
       01 OC3 USAGE OBJECT REFERENCE C3CV.
       01 OC4 USAGE OBJECT REFERENCE C4CV.
       01 OO1 USAGE OBJECT REFERENCE O1CV.
       01 OO2 USAGE OBJECT REFERENCE O2CV.
       01 OO3 USAGE OBJECT REFERENCE O3CV.
       01 OO4 USAGE OBJECT REFERENCE O4CV.
       01 OO5 USAGE OBJECT REFERENCE O5CV.
       01 OB USAGE OBJECT REFERENCE BCV.
       01 IJ USAGE OBJECT REFERENCE IJCV.
       01 UR USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE C1CV "NEW" RETURNING OC1.
           SET IJ TO OC1.
           INVOKE IJ "GETIT" RETURNING UR.
           INVOKE UR "SHOW".
           INVOKE C2CV "NEW" RETURNING OC2.
           SET IJ TO OC2.
           INVOKE IJ "GETIT" RETURNING UR.
           INVOKE UR "SHOW".
           INVOKE C3CV "NEW" RETURNING OC3.
           SET IJ TO OC3.
           INVOKE IJ "GETIT" RETURNING UR.
           INVOKE UR "SHOW".
           INVOKE C4CV "NEW" RETURNING OC4.
           SET IJ TO OC4.
           INVOKE IJ "GETIT" RETURNING UR.
           INVOKE UR "SHOW".
           INVOKE O1CV "NEW" RETURNING OO1.
           SET OB TO OO1.
           INVOKE OB "MAKE" RETURNING UR.
           INVOKE UR "SHOW".
           INVOKE O2CV "NEW" RETURNING OO2.
           SET OB TO OO2.
           INVOKE OB "MAKE" RETURNING UR.
           INVOKE UR "SHOW".
           INVOKE O3CV "NEW" RETURNING OO3.
           SET OB TO OO3.
           INVOKE OB "MAKE" RETURNING UR.
           INVOKE UR "SHOW".
           INVOKE O4CV "NEW" RETURNING OO4.
           SET OB TO OO4.
           INVOKE OB "MAKE" RETURNING UR.
           INVOKE UR "SHOW".
           INVOKE O5CV "NEW" RETURNING OO5.
           SET OB TO OO5.
           INVOKE OB "MAKE" RETURNING UR.
           INVOKE UR "SHOW".
           GOBACK.
       END PROGRAM PB1499RC.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IKCV.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       END METHOD SHOW.
       END INTERFACE IKCV.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. IJCV.
       PROCEDURE DIVISION.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GETIT.
       END INTERFACE IJCV.

       IDENTIFICATION DIVISION.
       CLASS-ID. KCV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IKCV.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IKCV.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "K-SHOW".
       END METHOD SHOW.
       END OBJECT.
       END CLASS KCV.

       IDENTIFICATION DIVISION.
       CLASS-ID. C1CV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS KCV
           INTERFACE IJCV.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IJCV.
       PROCEDURE DIVISION.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
           INVOKE KCV "NEW" RETURNING R.
       END METHOD GETIT.
       END OBJECT.
       END CLASS C1CV.

       IDENTIFICATION DIVISION.
       CLASS-ID. C2CV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS KCV
           INTERFACE IJCV.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IJCV.
       PROCEDURE DIVISION.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE KCV.
       PROCEDURE DIVISION RETURNING R.
           INVOKE KCV "NEW" RETURNING R.
       END METHOD GETIT.
       END OBJECT.
       END CLASS C2CV.

       IDENTIFICATION DIVISION.
       CLASS-ID. C3CV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS KCV
           INTERFACE IKCV
           INTERFACE IJCV.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IJCV.
       PROCEDURE DIVISION.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE IKCV.
       PROCEDURE DIVISION RETURNING R.
           INVOKE KCV "NEW" RETURNING R.
       END METHOD GETIT.
       END OBJECT.
       END CLASS C3CV.

       IDENTIFICATION DIVISION.
       CLASS-ID. C4CV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IJCV.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IJCV.
       PROCEDURE DIVISION.
       METHOD-ID. GETIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD GETIT.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "C4-SHOW".
       END METHOD SHOW.
       END OBJECT.
       END CLASS C4CV.

       IDENTIFICATION DIVISION.
       CLASS-ID. BCV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS KCV.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
           INVOKE KCV "NEW" RETURNING R.
       END METHOD MAKE.
       END OBJECT.
       END CLASS BCV.

       IDENTIFICATION DIVISION.
       CLASS-ID. O1CV INHERITS FROM BCV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BCV
           CLASS KCV.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION RETURNING R.
           INVOKE KCV "NEW" RETURNING R.
       END METHOD MAKE.
       END OBJECT.
       END CLASS O1CV.

       IDENTIFICATION DIVISION.
       CLASS-ID. O2CV INHERITS FROM BCV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BCV
           CLASS KCV.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE KCV.
       PROCEDURE DIVISION RETURNING R.
           INVOKE KCV "NEW" RETURNING R.
       END METHOD MAKE.
       END OBJECT.
       END CLASS O2CV.

       IDENTIFICATION DIVISION.
       CLASS-ID. O3CV INHERITS FROM BCV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BCV
           CLASS KCV
           INTERFACE IKCV.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE IKCV.
       PROCEDURE DIVISION RETURNING R.
           INVOKE KCV "NEW" RETURNING R.
       END METHOD MAKE.
       END OBJECT.
       END CLASS O3CV.

       IDENTIFICATION DIVISION.
       CLASS-ID. O4CV INHERITS FROM BCV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BCV.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           SET R TO SELF.
       END METHOD MAKE.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
           DISPLAY "O4-SHOW".
       END METHOD SHOW.
       END OBJECT.
       END CLASS O4CV.

       IDENTIFICATION DIVISION.
       CLASS-ID. O5CV INHERITS FROM O3CV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS O3CV
           CLASS KCV
           INTERFACE IKCV.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE IKCV.
       PROCEDURE DIVISION RETURNING R.
           INVOKE KCV "NEW" RETURNING R.
       END METHOD MAKE.
       END OBJECT.
       END CLASS O5CV.
*>--- test
*> id: pb972-raising-class-not-in-interface
*> rules: [GR-9.3.8.2.3-9]
*> portable: unverified
*>---
      *> kb/Work PB972 - REJECT half of 2002/pb972_raising_conformance.
      *> ISO 9.3.8.2.3 rule 9: "If the RAISING phrase is specified in the
      *> procedure division header of the method in interface-1, the
      *> corresponding method in interface-2 specifies the RAISING phrase
      *> following these rules" - b) an object-class-name needs the same
      *> class or a superclass (same FACTORY presence), or an interface
      *> the object implements. The class method raises PB972NBE; the
      *> interface's method has NO RAISING phrase at all (the measured
      *> repro of the note: it compiled and ran clean).
      *> Expected: COBOL0841 naming rule 9 b)
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB972NBI.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       PROCEDURE DIVISION.
       END METHOD WORK.
       END INTERFACE PB972NBI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB972NBE.
       END CLASS PB972NBE.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB972NBC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB972NBE
           INTERFACE PB972NBI.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS PB972NBI.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       PROCEDURE DIVISION RAISING PB972NBE.
           DISPLAY "IN WORK".
       END METHOD WORK.
       END OBJECT.
       END CLASS PB972NBC.
*>--- test
*> id: pb972-raising-exception-name-differs
*> rules: [GR-9.3.8.2.3-9]
*> portable: unverified
*>---
      *> kb/Work PB972 - REJECT half of 2002/pb972_raising_conformance.
      *> ISO 9.3.8.2.3 rule 9: "If the RAISING phrase is specified in the
      *> procedure division header of the method in interface-1, the
      *> corresponding method in interface-2 specifies the RAISING phrase
      *> following these rules" - a) an exception-name needs "the same
      *> exception-name". The class (interface-1, 9.3.11) raises
      *> EC-USER-PB972B where its interface lists only EC-USER-PB972A.
      *> Expected: COBOL0841 naming rule 9 a)
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB972NAI.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       PROCEDURE DIVISION RAISING EC-USER-PB972A.
       END METHOD WORK.
       END INTERFACE PB972NAI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB972NAC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB972NAI.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS PB972NAI.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       PROCEDURE DIVISION RAISING EC-USER-PB972B.
           DISPLAY "IN WORK".
       END METHOD WORK.
       END OBJECT.
       END CLASS PB972NAC.
*>--- test
*> id: pb972-raising-interface-not-inherited
*> rules: [GR-9.3.8.2.3-9]
*> portable: unverified
*>---
      *> kb/Work PB972 - REJECT half of 2002/pb972_raising_conformance.
      *> ISO 9.3.8.2.3 rule 9: "If the RAISING phrase is specified in the
      *> procedure division header of the method in interface-1, the
      *> corresponding method in interface-2 specifies the RAISING phrase
      *> following these rules" - c) an interface-name needs "the same
      *> interface-name or the name of an interface inherited by that
      *> interface". The class raises PB972NCA; its interface lists
      *> PB972NCB, which INHERITS PB972NCA - the WRONG direction.
      *> Expected: COBOL0841 naming rule 9 c)
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB972NCA.
       END INTERFACE PB972NCA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB972NCB INHERITS PB972NCA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB972NCA.
       END INTERFACE PB972NCB.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB972NCI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB972NCB.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       PROCEDURE DIVISION RAISING PB972NCB.
       END METHOD WORK.
       END INTERFACE PB972NCI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB972NCC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB972NCA
           INTERFACE PB972NCI.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS PB972NCI.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       PROCEDURE DIVISION RAISING PB972NCA.
           DISPLAY "IN WORK".
       END METHOD WORK.
       END OBJECT.
       END CLASS PB972NCC.
