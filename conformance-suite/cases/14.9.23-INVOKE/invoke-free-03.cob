*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1051-by-value-literal-alphanumeric
*> rules: [SR-14.9.23.3-16]
*> portable: unverified
*>---
      *> kb/Work PB1051 -- ISO 14.9.23.3 SR16 (cite.py --check 14.9.23.3 "If literal-2 or its
      *> corresponding formal parameter is specified with the BY VALUE phrase, literal-2 shall be a
      *> numeric literal" -> OK 14.9.23.3 16)): "AB" is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBVN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBVN2.
       01 N PIC S9(4) COMP-5 VALUE 42.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBVN2 "NEW" RETURNING O.
           INVOKE O "M" USING BY VALUE "AB".
           STOP RUN.
       END PROGRAM PB1051N2.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN2 INHERITS FROM BASE.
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
       01 LN PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING BY VALUE LN.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBVN2.
*>--- test
*> id: oo_factory
*> rules: [SR-14.9.23.3-3]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOFAC1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FANI
           CLASS FDOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE FANI.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE FANI "BUMP".
           INVOKE FANI "BUMP".
           INVOKE FDOG "BUMP".
           INVOKE FANI "SHOW".
           INVOKE FDOG "SHOW".
           INVOKE FDOG "MAKE" RETURNING A.
           INVOKE A "SPEAK".
           GOBACK.
       END PROGRAM OOFAC1.

       IDENTIFICATION DIVISION.
       CLASS-ID. FANI INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FC PIC 9(2) VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
       MAIN.
           ADD 1 TO FC.
       END METHOD BUMP.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "FC=" FC.
       END METHOD SHOW.
       METHOD-ID. MAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-O USAGE OBJECT REFERENCE FANI.
       PROCEDURE DIVISION RETURNING LK-O.
       MAIN.
           INVOKE SELF "NEW" RETURNING LK-O.
       END METHOD MAKE.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "GENERIC".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS FANI.

       IDENTIFICATION DIVISION.
       CLASS-ID. FDOG INHERITS FROM FANI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS FANI.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WOOF".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS FDOG.
*>--- test
*> id: pb1548-new-without-base
*> rules: [SR-14.9.23.3-3]
*> portable: unverified
*>---
      *> ISO §2023:14.9.23.3 SR3: "If object-class-name-1 is specified, literal-1 shall be specified. The value of
      *> literal-1 shall be the name of a method defined in the factory interface of object-class-name-1."
      *>                                                            cite.py: OK §2023:14.9.23.3 SR3
      *> New is not predefined for every class: §2023:16.2 "The interface BaseFactoryInterface specifies the factory
      *> interface of the BASE class" (cite.py: OK §2023:16.2), and a class has BASE's methods only by inheriting it
      *> (§2023:9.3.9). PB1548NC has no INHERITS clause, so its factory interface is empty and "NEW" names no method
      *> of it (kb/Work PB1548) -> COBOL2448. Before PB1548 this compiled: New was treated as predefined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1548NM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1548NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB1548NC.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1548NC "NEW" RETURNING O
           STOP RUN.
       END PROGRAM PB1548NM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1548NC.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "M".
       END METHOD M.
       END OBJECT.
       END CLASS PB1548NC.
*>--- test
*> id: pb1136-invoke-class-name-identifier-2
*> rules: [SR-14.9.23.3-3, SR-14.9.23.3-7]
*> portable: unverified
*>---
      *> ISO §2023:14.9.23.3 SR3: "If object-class-name-1 is specified, literal-1
      *> shall be specified."  (SR7: "Identifier-2 may be specified only when
      *> identifier-1 is a universal object reference.")  PB1136C2 is a
      *> class-name, so the method name held in MA is refused under SR3 -
      *> the compile used to resolve PB1136C2 as a data item first and print
      *> the resolver's false "'PB1136C2' is not defined".  kb/Work PB1136.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1136C2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MA PIC X(5) VALUE "GREET".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1136C2 MA.
           STOP RUN.
       END PROGRAM PB1136N2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1136C2 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. GREET.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "HI".
       END METHOD GREET.
       END FACTORY.
       END CLASS PB1136C2.
*>--- test
*> id: pb1136-invoke-active-class-method
*> rules: [SR-14.9.23.3-4]
*> portable: unverified
*>---
      *> ISO §2023:14.9.23.3 SR4d: "If identifier-1 references an object
      *> reference described with the ACTIVE-CLASS phrase and without the
      *> FACTORY phrase, literal-1 shall be the name of a method contained in
      *> the instance interface of the class containing the INVOKE
      *> statement."  PB1136C4 has no instance method NOPE, so the INVOKE
      *> through the ACTIVE-CLASS reference R is refused under SR4 d) - the
      *> diagnostic used to print SR4 b) (the object-class-name arm) for
      *> every non-factory typed receiver.  kb/Work PB1136.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N4.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1136N4.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1136C4 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION.
       MAIN.
           SET R TO SELF.
           INVOKE R "NOPE".
       END METHOD WORK.
       END OBJECT.
       END CLASS PB1136C4.
*>--- test
*> id: pb1136-invoke-self-method
*> rules: [SR-14.9.23.3-4]
*> portable: unverified
*>---
      *> ISO §2023:14.9.23.3 SR4g: "If identifier-1 references the predefined
      *> object reference SELF and the method containing the INVOKE statement
      *> is an instance method, literal-1 shall be the name of a method
      *> contained in the instance interface of the class containing the
      *> INVOKE statement."  PB1136C5 has no instance method NOPE, so the
      *> diagnostic names SR4 g) - it used to print the range "SR4f-SR4i"
      *> for every SELF/SUPER arm.  kb/Work PB1136.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1136N5.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1136N5.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1136C5 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. WORK.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SELF "NOPE".
       END METHOD WORK.
       END OBJECT.
       END CLASS PB1136C5.
*>--- test
*> id: oo-interface-arg-mismatch
*> rules: [SR-14.9.23.3-5]
*> portable: unverified
*>---
*> ISO §2023:4.2.2 conformance checking, the INTERFACE leg (§2023:14.9.23.3 SR4e -> §2023:14.8.2.3.2 rule 2): an INVOKE
*> through an INTERFACE-typed receiver checks each BY REFERENCE argument's description against the resolved
*> PROTOTYPE - here the argument is PIC 9(6) against the prototype's PIC 9(4) formal (digit-count mismatch),
*> which the C# projection alone could never reject (both project to ref long - the D-I1 lossy-projection
*> fact). Must fail at bind with the 0828-band conformance diagnostic.
IDENTIFICATION DIVISION.
PROGRAM-ID. OOIFN1.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS CCALCIN
    INTERFACE ICALCN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C USAGE OBJECT REFERENCE ICALCN.
01 WS-WIDE PIC 9(6) VALUE 000007.
PROCEDURE DIVISION.
MAIN.
    INVOKE CCALCIN "NEW" RETURNING C.
    INVOKE C "ADDV" USING WS-WIDE.
    STOP RUN.
END PROGRAM OOIFN1.

IDENTIFICATION DIVISION.
INTERFACE-ID. ICALCN.
PROCEDURE DIVISION.
METHOD-ID. ADDV.
DATA DIVISION.
LINKAGE SECTION.
01 LK-V PIC 9(4).
PROCEDURE DIVISION USING LK-V.
END METHOD ADDV.
END INTERFACE ICALCN.

IDENTIFICATION DIVISION.
CLASS-ID. CCALCIN INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT. IMPLEMENTS ICALCN.
PROCEDURE DIVISION.
METHOD-ID. ADDV.
DATA DIVISION.
LINKAGE SECTION.
01 LK-V PIC 9(4).
PROCEDURE DIVISION USING LK-V.
MAIN.
    CONTINUE.
END METHOD ADDV.
END OBJECT.
END CLASS CCALCIN.
*>--- test
*> id: pb1051-by-reference-argument-by-value-formal
*> rules: [SR-14.9.23.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1051 -- ISO 14.9.23.3 SR5 a) (cite.py --check 14.9.23.3 "If a BY CONTENT or BY
      *> REFERENCE phrase is specified for an argument, a BY REFERENCE phrase shall be specified or
      *> implied for the corresponding formal parameter" -> OK 14.9.23.3 5) a)): the formal is BY VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051N3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBVN3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBVN3.
       01 N PIC S9(4) COMP-5 VALUE 42.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBVN3 "NEW" RETURNING O.
           INVOKE O "M" USING BY REFERENCE N.
           STOP RUN.
       END PROGRAM PB1051N3.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN3 INHERITS FROM BASE.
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
       01 LN PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING BY VALUE LN.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBVN3.
*>--- test
*> id: pb1051-by-value-argument-by-reference-formal
*> rules: [SR-14.9.23.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1051 -- ISO 14.9.23.3 SR5 b) (cite.py --check 14.9.23.3 "If a BY VALUE phrase is
      *> specified for an argument, a BY VALUE phrase shall be specified or implied for the corresponding
      *> formal parameter" -> OK 14.9.23.3 5) b)): the formal is BY REFERENCE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1051N4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CBVN4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CBVN4.
       01 N PIC S9(4) COMP-5 VALUE 42.
       01 X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CBVN4 "NEW" RETURNING O.
           INVOKE O "M" USING BY VALUE N.
           STOP RUN.
       END PROGRAM PB1051N4.

       IDENTIFICATION DIVISION.
       CLASS-ID. CBVN4 INHERITS FROM BASE.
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
       01 LN PIC S9(4) COMP-5.
       PROCEDURE DIVISION USING LN.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS CBVN4.
*>--- test
*> id: pb1116_strong_group_object_leaf
*> rules: [SR-14.9.23.3-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1116 -- a strongly-typed group whose subordinate is an
      *> object reference crosses an INVOKE. ISO 14.8.2.2: "If either the
      *> formal parameter or the corresponding argument is a
      *> strongly-typed group item, both shall be of the same type" -- G,
      *> H and LG/RG are all TYPE T, and the program's T and the class's T
      *> are equivalent type declarations (8.5.3.1), so every pairing
      *> conforms (14.9.23.3 SR5 c)) and none needs a character image.
      *> (1) BY REFERENCE: TAKEG sees TX ABC, TN(2) 042 and a set TA, and
      *>     its MOVEs (TX XYZ, TN(1) 7) are visible to the caller:
      *>     REF:XYZ N1=007.
      *> (2) BY CONTENT: TAKEG sees DEF; its MOVE does not come back:
      *>     CON:DEF.
      *> (3) RETURNING (14.8.3.2, same type): MAKEG returns TX RET and TA
      *>     set to SELF, the very object O references: RET:RET, SAMEOBJ.
      *> (4) INVOKE SELF between two methods of the class: SELF-REF:QQQ.
      *> OO and strong type declarations are COBOL 2002 introductions.
       IDENTIFICATION DIVISION.
       CLASS-ID. P1116K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 TA USAGE OBJECT REFERENCE.
          05 TX PIC X(3).
          05 TN PIC 9(3) OCCURS 2.
       PROCEDURE DIVISION.
       METHOD-ID. TAKEG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LG TYPE T.
       PROCEDURE DIVISION USING LG.
           DISPLAY "LX=" TX OF LG " N2=" TN OF LG (2)
           IF TA OF LG = NULL
               DISPLAY "TA:NULL"
           ELSE
               DISPLAY "TA:SET"
           END-IF
           MOVE "XYZ" TO TX OF LG
           MOVE 7 TO TN OF LG (1)
           GOBACK.
       END METHOD TAKEG.
       METHOD-ID. MAKEG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RG TYPE T.
       PROCEDURE DIVISION RETURNING RG.
           MOVE "RET" TO TX OF RG
           SET TA OF RG TO SELF
           GOBACK.
       END METHOD MAKEG.
       METHOD-ID. SETQ.
       DATA DIVISION.
       LINKAGE SECTION.
       01 QG TYPE T.
       PROCEDURE DIVISION USING QG.
           MOVE "QQQ" TO TX OF QG
           GOBACK.
       END METHOD SETQ.
       METHOD-ID. RUNSELF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 SG TYPE T.
       PROCEDURE DIVISION.
           INVOKE SELF "SETQ" USING SG
           DISPLAY "SELF-REF:" TX OF SG
           GOBACK.
       END METHOD RUNSELF.
       END OBJECT.
       END CLASS P1116K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1116M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1116K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF STRONG.
          05 TA USAGE OBJECT REFERENCE.
          05 TX PIC X(3).
          05 TN PIC 9(3) OCCURS 2.
       01 G TYPE T.
       01 H TYPE T.
       01 O USAGE OBJECT REFERENCE P1116K.
       PROCEDURE DIVISION.
           INVOKE P1116K "NEW" RETURNING O
           MOVE "ABC" TO TX OF G
           MOVE 42 TO TN OF G (2)
           SET TA OF G TO O
           INVOKE O "TAKEG" USING G
           DISPLAY "REF:" TX OF G " N1=" TN OF G (1)
           MOVE "DEF" TO TX OF G
           INVOKE O "TAKEG" USING BY CONTENT G
           DISPLAY "CON:" TX OF G
           INVOKE O "MAKEG" RETURNING H
           DISPLAY "RET:" TX OF H
           IF TA OF H = O
               DISPLAY "SAMEOBJ"
           ELSE
               DISPLAY "OTHER"
           END-IF
           INVOKE O "RUNSELF"
           GOBACK.
       END PROGRAM P1116M.
*>--- test
*> id: pb6342-invoke-by-reference-restricted-address-unrestricted-formal
*> rules: [SR-14.9.23.3-5, GR-14.8.2.3.2-4]
*> portable: unverified
*>---
      *> kb/Work PB6342 - the INVOKE twin of pb6342-call-by-reference-restricted-address-unrestricted-formal: BY
      *> REFERENCE the INVOKE argument lane asks the symmetric regime.
      *> 14.9.23.3 SR5c: "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3, Returning items
      *>   apply."   cite.py: OK  14.9.23.3 SR5c
      *> 14.8.2.3.2 GR4b: "If either is a restricted pointer, both shall be restricted and of the same type."
      *>   cite.py: OK  14.8.2.3.2 GR4b
      *> ADDRESS OF PROGRAM PBT6342J names a program-prototype, so it is a program-pointer restricted to it; MR's formal
      *> UF is unrestricted, so only one of the two is restricted and the INVOKE BY REFERENCE is refused, although the
      *> same pair passed BY CONTENT is legal (pb6342_invoke_restricted_address_content_value_unrestricted_formal).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342J IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT6342J.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB6342L INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MR.
       DATA DIVISION.
       LINKAGE SECTION.
       01 UF USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING UF.
           GOBACK.
       END METHOD MR.
       END OBJECT.
       END CLASS PB6342L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342J.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6342L
           PROGRAM PBT6342J.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB6342L.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB6342L "NEW" RETURNING O
           INVOKE O "MR" USING BY REFERENCE ADDRESS OF PROGRAM PBT6342J
           STOP RUN.
       END PROGRAM PB6342J.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342J.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PBT6342J.
*>--- test
*> id: pb6342_invoke_restricted_address_content_value_unrestricted_formal
*> rules: [SR-14.9.23.3-5, GR-14.8.2.3.3-2, SR-14.9.39.3-22]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> kb/Work PB6342 - the INVOKE twin of pb6342_restricted_address_content_value_unrestricted_formal: the INVOKE
      *> argument lane hands the passing mode to the same program-pointer store predicate the CALL lane asks.
      *> 14.9.23.3 SR5c: "The rules for conformance as specified in 14.8.2, Parameters and 14.8.3, Returning items
      *>   apply."   cite.py: OK  14.9.23.3 SR5c
      *> 14.8.2.3.3 GR2: "the conformance rules shall be the same as if a SET statement were performed"
      *>   cite.py: OK  14.8.2.3.3 GR2
      *> 14.9.39.3 SR22: "If identifier-7 references a restricted program-pointer, identifier-8 shall be the predefined
      *>   address NULL ..."   cite.py: OK  14.9.39.3 SR22
      *> ADDRESS OF PROGRAM PBT6342I names a program-prototype, so it is a program-pointer restricted to it. Passed
      *> BY CONTENT (to MC's implied BY REFERENCE formal, SR5a) and BY VALUE (implied by MV's BY VALUE formal), each is
      *> the SET of GR2, and SR22 constrains only a RESTRICTED receiver: the unrestricted formals UF and VF take it, and
      *> each method sees the address of the program compiled below (8.4.3.13.4 GR2), so each prints SET. The BY
      *> REFERENCE regime, which refuses the same pair, is the refused witness
      *> wiseowl/diagnostics/pb6342-invoke-by-reference-restricted-address-unrestricted-formal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342I IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT6342I.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB6342K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 UF USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING UF.
           IF UF = NULL
               DISPLAY "content: NULL"
           ELSE
               DISPLAY "content: SET"
           END-IF.
       END METHOD MC.
       IDENTIFICATION DIVISION.
       METHOD-ID. MV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 VF USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION USING BY VALUE VF.
           IF VF = NULL
               DISPLAY "value: NULL"
           ELSE
               DISPLAY "value: SET"
           END-IF.
       END METHOD MV.
       END OBJECT.
       END CLASS PB6342K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6342I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB6342K
           PROGRAM PBT6342I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB6342K.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB6342K "NEW" RETURNING O
           INVOKE O "MC" USING BY CONTENT ADDRESS OF PROGRAM PBT6342I
           INVOKE O "MV" USING ADDRESS OF PROGRAM PBT6342I
           STOP RUN.
       END PROGRAM PB6342I.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT6342I.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           GOBACK.
       END PROGRAM PBT6342I.
