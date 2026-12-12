*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1c28_self_super_invoking_object
*> rules: [GR-8.4.3.8.4-1, GR-8.4.3.8.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:8.4.3.8.4 GR1/GR3 — SELF and SUPER reference the invoking
      *> object; SUPER resolution skips the containing class AND every
      *> subclass of it. Chain: A=L1C28CA <- B=L1C28CB <- C=L1C28CC.
      *> The root inherits the standard class BASE (§2023:16.1), whose New creates
      *> every object below (kb/Work PB1548 made INHERITS FROM BASE bind).
      *> GR1: "SELF and SUPER both reference the object that was used
      *>   to invoke the method in which the reference to SELF or SUPER
      *>   appears."
      *>   cite.py: OK  §2023:8.4.3.8.4 GR1  (General rules)
      *> GR2 (the SELF legs): "If SELF is specified for a method
      *>   invocation, the method resolution is based upon the set of
      *>   methods defined for the runtime class of the object
      *>   referenced by SELF."
      *>   cite.py: OK  §2023:8.4.3.8.4 GR2  (General rules)
      *> GR3: "If SUPER is specified for a method invocation, ...
      *>   ignores all the methods defined in the class containing the
      *>   invocation and all the methods defined in any subclass of
      *>   that class."
      *>   cite.py: OK  §2023:8.4.3.8.4 GR3  (General rules)
      *> M is defined in A, overridden in B and in C; WHO is defined in
      *> A and overridden only in C; BUMP (A only) counts in A's
      *> per-object datum CNT. OC is an object of C, OB of B.
      *> Derivation, by output line:
      *>  1-2 INVOKE OC "M": C.M prints C.M, then SUPER "M" ignores C's
      *>      own M (GR3) and resolves in the superclass B: B.M.
      *>  3-4 INVOKE OC "X" (X in B only): B.X's SUPER "M" ignores B's
      *>      M AND C's M - C is a subclass of the containing class B
      *>      (GR3) - so A.M runs, although the runtime object is a C.
      *>      Inside A.M, SELF is still OC (GR1), so SELF "WHO"
      *>      resolves on runtime class C (GR2): C.WHO.
      *>  5-6 INVOKE OB "X": same path, but SELF is OB, class B has no
      *>      WHO of its own, so A.WHO.
      *>  7-9 INVOKE OC "Z": C.Z does SUPER "BUMP" then SELF "BUMP";
      *>      both reference OC (GR1), so A's per-object CNT goes 1, 2;
      *>      main then INVOKEs OC "BUMP" directly: 3. A SUPER that
      *>      referenced any other object would print CNT=1 twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C28M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C28CB
           CLASS L1C28CC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OC USAGE OBJECT REFERENCE L1C28CC.
       01 OB USAGE OBJECT REFERENCE L1C28CB.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1C28CC "NEW" RETURNING OC
           INVOKE L1C28CB "NEW" RETURNING OB
           INVOKE OC "M"
           INVOKE OC "X"
           INVOKE OB "X"
           INVOKE OC "Z"
           INVOKE OC "BUMP"
           GOBACK.
       END PROGRAM L1C28M.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C28CA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "A.M"
           INVOKE SELF "WHO".
       END METHOD M.
       METHOD-ID. WHO.
       PROCEDURE DIVISION.
           DISPLAY "A.WHO".
       END METHOD WHO.
       METHOD-ID. BUMP.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           DISPLAY "CNT=" CNT.
       END METHOD BUMP.
       END OBJECT.
       END CLASS L1C28CA.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C28CB INHERITS FROM L1C28CA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C28CA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "B.M".
       END METHOD M.
       METHOD-ID. X.
       PROCEDURE DIVISION.
           INVOKE SUPER "M".
       END METHOD X.
       END OBJECT.
       END CLASS L1C28CB.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C28CC INHERITS FROM L1C28CB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C28CB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C.M"
           INVOKE SUPER "M".
       END METHOD M.
       METHOD-ID. WHO OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "C.WHO".
       END METHOD WHO.
       METHOD-ID. Z.
       PROCEDURE DIVISION.
           INVOKE SUPER "BUMP"
           INVOKE SELF "BUMP".
       END METHOD Z.
       END OBJECT.
       END CLASS L1C28CC.
*>--- test
*> id: oo_self_polymorphic
*> rules: [GR-8.4.3.8.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:8.4.3.8 / §2023:11.7 — POLYMORPHIC INVOKE SELF across inheritance. ANIMAL.DESCRIBE (inherited by
      *> DOG) calls INVOKE SELF "SOUND". On a DOG instance, SELF SOUND dispatches virtually (callvirt) to DOG's
      *> override → "WOOF", NOT the base ANIMAL.SOUND "GENERIC". Proves INVOKE SELF is virtual + composes with
      *> INHERITS + multi-method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POLYSELF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL
           CLASS DOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE DOG.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE DOG "NEW" RETURNING D.
           INVOKE D "DESCRIBE".
           GOBACK.
       END PROGRAM POLYSELF.

       IDENTIFICATION DIVISION.
       CLASS-ID. ANIMAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. DESCRIBE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DESCRIBING:".
           INVOKE SELF "SOUND".
       END METHOD DESCRIBE.
       METHOD-ID. SOUND.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "GENERIC".
       END METHOD SOUND.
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
       PROCEDURE DIVISION.
       METHOD-ID. SOUND OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "WOOF".
       END METHOD SOUND.
       END OBJECT.
       END CLASS DOG.
*>--- test
*> id: pb5580-qualified-super-at-85
*> rules: [GR-8.4.3.8.4-4]
*> portable: unverified
*>---
*> The below-edition twin of pb5580_super_reaches_shadowed_method (kb/Work PB5580): class-name-1 OF SUPER
*> naming a later superclass is object orientation, a COBOL-2002 introduction, so at --std 85 the class
*> definition itself is refused (COBOL0900). From 2002 the SUPER runs the named superclass's method.
CLASS-ID. Q85C INHERITS FROM Q85A Q85B.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS Q85A
    CLASS Q85B.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. RUNB.
PROCEDURE DIVISION.
    INVOKE Q85B OF SUPER "M1".
END METHOD RUNB.
END OBJECT.
END CLASS Q85C.
CLASS-ID. Q85A.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M1.
PROCEDURE DIVISION.
    DISPLAY "A-M1".
END METHOD M1.
END OBJECT.
END CLASS Q85A.
CLASS-ID. Q85B.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. M1.
PROCEDURE DIVISION.
    DISPLAY "B-M1".
END METHOD M1.
END OBJECT.
END CLASS Q85B.
*>--- test
*> id: pb1551-self-receiving
*> rules: [SR-8.4.3.8.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1551 - ISO 8.4.3.8.3 SR2: "This identifier format shall not
      *> be specified as a receiving operand." (cite.py: OK 8.4.3.8.3 2))
      *> SELF as the RECEIVING operand of SET. The first SET is the legal
      *> direction (SELF the sender); the second writes SELF as the receiver,
      *> which only SR2 forbids. Every receiving position parses SELF so the
      *> receiving chokepoint names SR2 (COBOL3978) - it used to be a parse
      *> error re-coded to 8.9 (COBOL0901, a reserved word misused).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551SM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB1551SM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551SC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           SET O TO SELF
           SET SELF TO O.
       END METHOD M1.
       END OBJECT.
       END CLASS PB1551SC.
*>--- test
*> id: pb1551-super-receiving
*> rules: [SR-8.4.3.8.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1551 - ISO 8.4.3.8.3 SR2 (cite.py: OK 8.4.3.8.3 2)): SUPER,
      *> the same identifier format as SELF, written as the receiving operand
      *> of SET ... TO NULL. SR2, not SR3 (SUPER's two homes), is the rule the
      *> receiving position breaks first; the chokepoint reports COBOL3978.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551UM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM PB1551UM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551UC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           MOVE 1 TO N
           SET SUPER TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS PB1551UC.
*>--- test
*> id: pb1551_receiving_identifier_routes
*> rules: [SR-8.4.3.8.3-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1551 - every receiving position parses the identifier
      *> formats that are never a receiving operand (SELF, SUPER, NULL, an
      *> object-view, an address-identifier) only so it can refuse each by
      *> its own ISO 8.4.3 rule. This program writes the LEGAL neighbours of
      *> each superset shape and pins that they still parse, route and run
      *> as before:
      *>   SET O TO SELF / IF O = SELF  - SELF the SENDER (8.4.3.8.4 GR1:
      *>                    "SELF and SUPER both reference the object that
      *>                    was used to invoke the method")       -> SAME
      *>   INVOKE ... RETURNING R       - a data reference receives the
      *>                    method's result
      *>   ALLOCATE ... RETURNING P, SET ADDRESS OF B TO P - SET Format 7's
      *>                    own receiver ADDRESS OF data-name-1 is no
      *>                    data-address-identifier (Annex D.9.2.1) and
      *>                    keeps its format; B shows the stored text -> ABCD
      *>   SET P2 TO ADDRESS OF B, IF P2 = P - the data-address-identifier
      *>                    as the SENDER (8.4.3.11.4 GR1)        -> EQ
      *>   ADD 1 TO N GIVING M, MULTIPLY 2 BY M - the mixed arithmetic
      *>                    operand as Format 2's sender and Format 1's
      *>                    receiver: M = (0 + 1) * 2             -> 0002
      *>   SET PP TO ADDRESS OF PROGRAM, CALL PP - the program-address-
      *>                    identifier as the SENDER (8.4.3.13.4)  -> SUB
      *>   SET U TO NULL, IF U = NULL   - NULL the SENDER         -> NUL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551PM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1551PC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE PB1551PC.
       01 U  USAGE OBJECT REFERENCE.
       01 R  PIC X(4).
       01 P  USAGE POINTER.
       01 P2 USAGE POINTER.
       01 PP USAGE PROGRAM-POINTER.
       01 N  PIC 9(4) VALUE 0.
       01 M  PIC 9(4) VALUE 0.
       01 B  PIC X(4) BASED.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB1551PC "NEW" RETURNING OB
           INVOKE OB "ISSELF" RETURNING R
           DISPLAY R
           ALLOCATE 4 CHARACTERS RETURNING P
           SET ADDRESS OF B TO P
           MOVE "ABCD" TO B
           DISPLAY B
           SET P2 TO ADDRESS OF B
           IF P2 = P DISPLAY "EQ" ELSE DISPLAY "NE" END-IF
           FREE P
           ADD 1 TO N GIVING M
           MULTIPLY 2 BY M
           DISPLAY M
           SET PP TO ADDRESS OF PROGRAM "PB1551PS"
           CALL PP
           SET U TO NULL
           IF U = NULL DISPLAY "NUL" ELSE DISPLAY "OBJ" END-IF
           GOBACK.
       END PROGRAM PB1551PM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551PS.
       PROCEDURE DIVISION.
       MAIN-S.
           DISPLAY "SUB"
           GOBACK.
       END PROGRAM PB1551PS.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551PC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ISSELF.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       LINKAGE SECTION.
       01 RS PIC X(4).
       PROCEDURE DIVISION RETURNING RS.
           SET O TO SELF
           IF O = SELF MOVE "SAME" TO RS ELSE MOVE "DIFF" TO RS END-IF.
       END METHOD ISSELF.
       END OBJECT.
       END CLASS PB1551PC.
*>--- test
*> id: pb1425-super-operand
*> rules: [SR-8.4.3.8.3-3, FMT-8.4.3.8.2]
*> portable: unverified
*>---
      *> kb/Work PB1425 - ISO 8.4.3.8.3 SR3: "SUPER may be specified only as the object in an object-property
      *>   identifier or as the object used to invoke a method with the INVOKE statement or an inline invocation
      *>   of a method." SUPER as a relation operand is neither, so it is refused by SR3 (COBOL2900) - never by
      *>   a parse error, now that SELF and SUPER are identifiers of the expression tier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425SM.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB1425SM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425SA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. CMP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           SET O TO SELF
           IF O = SUPER DISPLAY "EQ" END-IF.
       END METHOD CMP.
       END OBJECT.
       END CLASS PB1425SA.
*>--- test
*> id: pb1425-super-qualifier-not-inherited
*> rules: [SR-8.4.3.8.3-4, FMT-8.4.3.8.2]
*> portable: unverified
*>---
      *> kb/Work PB1425. ISO 8.4.3.8.3 SR4: "Object-class-name-1 shall be the name of a class specified in the
      *> INHERITS clause of the containing class definition." PB1425NB INHERITS FROM PB1425NA, so the only
      *> object-class-name-1 its methods may write before OF SUPER is PB1425NA; naming the containing class itself
      *> (PB1425NB OF SUPER) is refused COBOL2777. Below 2002 there is no class definition at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425NM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425NB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OB USAGE OBJECT REFERENCE PB1425NB.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB1425NB "NEW" RETURNING OB
           INVOKE OB "SPEAK"
           STOP RUN.
       END PROGRAM PB1425NM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425NA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "ANIMAL".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS PB1425NA.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425NB INHERITS FROM PB1425NA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425NA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
           INVOKE PB1425NB OF SUPER "SPEAK".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS PB1425NB.
