      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1m7-method-prototype-override
      *> rules: [SR-11.7.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:11.7.3 SR2 — OVERRIDE on a METHOD-ID inside an
      *> INTERFACE-ID (a method prototype).
      *> Rule: "The OVERRIDE phrase shall not be specified in a method
      *> prototype."
      *> cite.py: OK  §2023:11.7.3 SR2  (Syntax rules)
      *> "Method definitions within an interface definition define
      *> method prototypes."
      *> cite.py: OK  §2023:9.3.7   (Method prototypes)
      *> General format §2023:11.7.2: METHOD-ID. method-name-1 [ OVERRIDE ]
      *> [ IS FINAL ] . — so `METHOD-ID. PING OVERRIDE.` is otherwise
      *> well-formed, and IS FINAL is NOT written, so SR8 (the sibling
      *> fixture l1c18-method-prototype-final) is not violated.  The
      *> prototype body is the same empty shape as that fixture's.
      *> Expected: COBOL4212 with the prototype message head.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M7OVM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1M7OVM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1M7OVI.
       PROCEDURE DIVISION.
       METHOD-ID. PING OVERRIDE.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE L1M7OVI.
      *>--- test
      *> id: pb6235-skeleton-override-final-method
      *> rules: [SR-11.7.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB6235 - ISO/IEC 1989:2023 section 11.7.3 SR3, second
      *> sentence: "The method in the superclass shall not be defined
      *> with the FINAL clause."  P6235BB writes SAY IS FINAL; the
      *> parameterized, unexpanded P6235BS (USING T) inherits from it
      *> and writes SAY OVERRIDE, so SAY is overridden though it is FINAL
      *> (COBOL0839), as it is in a class with no USING clause.
      *>   cite.py: OK  11.7.3 SR3  (Syntax rules)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6235BM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6235BM.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235BB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY IS FINAL.
       PROCEDURE DIVISION.
           DISPLAY "BASE".
       END METHOD SAY.
       END OBJECT.
       END CLASS P6235BB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235BS INHERITS FROM P6235BB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6235BB
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "SKELETON".
       END METHOD SAY.
       END OBJECT.
       END CLASS P6235BS.
      *>--- test
      *> id: pb6235-skeleton-override-no-superclass-method
      *> rules: [SR-11.7.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB6235 - ISO/IEC 1989:2023 section 11.7.3 SR3: "If the
      *> OVERRIDE phrase is specified, there shall be a method with the
      *> same method resolution signature as the method declared by this
      *> method definition defined in a superclass."  A syntax rule of
      *> every method definition, a parameterized class's included,
      *> whether or not anything expands the class (9.3.12; the
      *> definition binds as itself, kb/Work PB2051).
      *>   cite.py: OK  11.7.3 SR3  (Syntax rules)
      *> P6235A is parameterized (USING T) and nothing writes EXPANDS
      *> P6235A.  Its only superclass is BASE, which defines no method
      *> ZZQ, so ZZQ OVERRIDE violates SR3 and nothing else.  The class
      *> is refused on the ZZQ METHOD-ID, as it is without USING T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6235AM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6235AM.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235A INHERITS FROM BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ZZQ OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "ZZQ".
       END METHOD ZZQ.
       END OBJECT.
       END CLASS P6235A.
      *>--- test
      *> id: pb6235_skeleton_rules_legal
      *> rules: [SR-11.7.3-3, SR-11.7.3-9, SR-11.8.3-2, SR-8.4.3.9.3-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB6235, PB6236, PB6237 - the control of the refusals
      *> that follow from the parameterized definition's rules (11.7.3
      *> SR3 / SR9, 11.8.3 SR2, 8.4.3.9.3 SR7, 11.3.4 GR6): an
      *> UNEXPANDED parameterized class and interface that obey them
      *> are accepted, including the pairs that turn on a parameter-name
      *> and are asked of each expansion (9.3.8.2.4: "as if the actual
      *> parameter classes or interfaces were substituted").
      *>   cite.py: OK  9.3.8.2.4  (General rules)
      *> P6235LK (USING T) overrides SAY and PUT of its written
      *> superclass P6235LB with conforming headers, takes the formal T
      *> where P6235LB's TAKE takes the class P6235LV (the same
      *> description when T names P6235LV), implements P6235LI with
      *> SPEAK, and writes GET and SET PROPERTY BAL with one
      *> description.  P6235LF (USING B) overrides SHOW of a superclass
      *> that is the parameter-name B: what B names is known only in an
      *> expansion, so nothing is asked of the OVERRIDE here, nor of
      *> the SPEAK its OBJECT and FACTORY IMPLEMENTS P6235LI require
      *> and an actual B may define (PB6236 review R1-1).  P6235LP
      *> is a parameterized interface inheriting P6235LI.  Nothing
      *> expands any of them and the index-name IX is no parameter-name,
      *> so the program only displays PB6235-OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6235LM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "PB6235-OK".
           GOBACK.
       END PROGRAM P6235LM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6235LI.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE P6235LI.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235LV INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS P6235LV.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235LB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS P6235LV.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "BASE".
       END METHOD SAY.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY V.
       END METHOD PUT.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE P6235LV.
       PROCEDURE DIVISION USING R.
           CONTINUE.
       END METHOD TAKE.
       END OBJECT.
       END CLASS P6235LB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235LK INHERITS FROM P6235LB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6235LB
           CLASS T
           INTERFACE P6235LI.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS P6235LI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-BAL PIC 9(5).
       01 TB.
          05 E PIC X OCCURS 3 INDEXED BY IX.
       PROCEDURE DIVISION.
       METHOD-ID. SAY OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "SKELETON".
       END METHOD SAY.
       METHOD-ID. PUT OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY V.
       END METHOD PUT.
       METHOD-ID. TAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING R.
           CONTINUE.
       END METHOD TAKE.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "SPEAK".
       END METHOD SPEAK.
       METHOD-ID. GET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-R PIC 9(5).
       PROCEDURE DIVISION RETURNING LK-R.
       MAIN.
           MOVE W-BAL TO LK-R.
       END METHOD.
       METHOD-ID. SET PROPERTY BAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-V PIC 9(5).
       PROCEDURE DIVISION USING LK-V.
       MAIN.
           MOVE LK-V TO W-BAL.
       END METHOD.
       END OBJECT.
       END CLASS P6235LK.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235LF INHERITS FROM B USING B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS B
           INTERFACE P6235LI.
       IDENTIFICATION DIVISION.
       FACTORY.
       IMPLEMENTS P6235LI.
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS P6235LI.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "FORMAL BASE".
       END METHOD SHOW.
       END OBJECT.
       END CLASS P6235LF.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6235LP INHERITS FROM P6235LI USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE P6235LI
           CLASS T.
       END INTERFACE P6235LP.
      *>--- test
      *> id: pb6235-skeleton-redefines-without-override
      *> rules: [SR-11.7.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB6235 - ISO/IEC 1989:2023 section 11.7.3 SR4: "If the
      *> OVERRIDE phrase is not specified: a) if this method definition
      *> is contained in a class definition, no inherited method shall
      *> have the same method resolution signature as the method
      *> declared by this method definition".
      *>   cite.py: OK  11.7.3 SR4  (Syntax rules)
      *> P6235CB defines SAY; the
      *> parameterized, unexpanded P6235CS (USING T) inherits from it
      *> and defines SAY with no OVERRIDE phrase.  COBOL0837 on the
      *> METHOD-ID, as in a class with no USING clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6235CM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6235CM.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235CB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "BASE".
       END METHOD SAY.
       END OBJECT.
       END CLASS P6235CB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235CS INHERITS FROM P6235CB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6235CB
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "SKELETON".
       END METHOD SAY.
       END OBJECT.
       END CLASS P6235CS.
      *>--- test
      *> id: l1c18-method-prototype-final
      *> rules: [SR-11.7.3-8]
      *> portable: unverified
      *>---
      *> ISO §2023:11.7.3 SR8 — IS FINAL on a METHOD-ID inside an
      *> INTERFACE-ID (a method prototype).
      *> Rule: "The FINAL clause shall not be specified in a method
      *> prototype."
      *> cite.py: OK  §2023:11.7.3 SR8  (Syntax rules)
      *> "Method definitions within an interface definition define
      *> method prototypes."
      *> cite.py: OK  §2023:9.3.7   (Method prototypes)
      *> The interface inherits nothing and PING is its only prototype;
      *> no OVERRIDE is written, so only SR8 is violated.  Diagnostic
      *> COBOL4212 with the prototype message head.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C18G.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1C18G.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C18GI.
       PROCEDURE DIVISION.
       METHOD-ID. PING IS FINAL.
       PROCEDURE DIVISION.
       END METHOD PING.
       END INTERFACE L1C18GI.
      *>--- test
      *> id: pb6236-skeleton-override-signature-mismatch
      *> rules: [SR-11.7.3-9]
      *> portable: unverified
      *>---
      *> kb/Work PB6236 - ISO/IEC 1989:2023 section 11.7.3 SR9: when the
      *> method-name is the same as a method-name inherited or
      *> implemented by the containing definition, the parameter
      *> declarations, returning item and exceptions on the procedure
      *> division header "shall obey the rules of conformance according
      *> to 9.3.8.2.3".
      *>   cite.py: OK  11.7.3 SR9  (Syntax rules)
      *> P6236BB defines PUT USING a PIC 9(4) item.  The parameterized,
      *> unexpanded P6236BS (USING T) overrides PUT with a PIC X(4)
      *> formal: rule 2 of 9.3.8.2.3 asks the same data description for
      *> corresponding parameters, which no actual for T can change
      *> (COBOL0829), as in a class with no USING clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6236BM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6236BM.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6236BB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY V.
       END METHOD PUT.
       END OBJECT.
       END CLASS P6236BB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6236BS INHERITS FROM P6236BB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6236BB
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUT OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC X(4).
       PROCEDURE DIVISION USING V.
           DISPLAY V.
       END METHOD PUT.
       END OBJECT.
       END CLASS P6236BS.
