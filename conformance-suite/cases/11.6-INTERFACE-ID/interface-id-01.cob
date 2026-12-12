      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1p5_interface_inherits_multiple
      *> rules: [GR-11.6.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:11.6.4 GR2 — INHERITS names several interfaces and the
      *> inheriting interface has every method specification of each,
      *> transitively (9.3.10).
      *> 11.6.4 GR2: "The INHERITS clause specifies the names of
      *>   interfaces that are inherited by interface-name-1 according
      *>   to 9.3.10, Interface inheritance."
      *> 9.3.10: "The inheriting interface has all the method
      *>   specifications defined for the inherited interface
      *>   definition or definitions, including any method
      *>   specifications that the inherited definition or definitions
      *>   inherited."
      *> Shape: L1P5IC INHERITS FROM L1P5IA L1P5IB (two bases, no own
      *> method); L1P5ID INHERITS FROM L1P5IC and adds JUMP. OD is
      *> typed L1P5ID, so 14.9.23.3 SR4e requires each INVOKEd name to
      *> be "a method contained in the interface referenced by that
      *> interface-name": SPEAK (from L1P5IA, two levels up) and STEPS
      *> (from L1P5IB, whose RETURNING prototype is inherited whole)
      *> are contained only through GR2. Expected trace:
      *>   SPEAK          (L1P5K's SPEAK via the L1P5IA specification)
      *>   STEPS=42       (L1P5K's STEPS returns 42 into N PIC 99)
      *>   JUMP           (L1P5ID's own method)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1P5IFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1P5K
           INTERFACE L1P5ID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OD USAGE OBJECT REFERENCE L1P5ID.
       01 N  PIC 99.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1P5K "NEW" RETURNING OD.
           INVOKE OD "SPEAK".
           MOVE 0 TO N.
           INVOKE OD "STEPS" RETURNING N.
           DISPLAY "STEPS=" N.
           INVOKE OD "JUMP".
           GOBACK.
       END PROGRAM L1P5IFM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1P5IA.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE L1P5IA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1P5IB.
       PROCEDURE DIVISION.
       METHOD-ID. STEPS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC 99.
       PROCEDURE DIVISION RETURNING LS-N.
       END METHOD STEPS.
       END INTERFACE L1P5IB.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1P5IC INHERITS FROM L1P5IA L1P5IB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1P5IA
           INTERFACE L1P5IB.
       END INTERFACE L1P5IC.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1P5ID INHERITS FROM L1P5IC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1P5IC.
       PROCEDURE DIVISION.
       METHOD-ID. JUMP.
       PROCEDURE DIVISION.
       END METHOD JUMP.
       END INTERFACE L1P5ID.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1P5K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE L1P5ID.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1P5ID.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SPEAK".
       END METHOD SPEAK.
       METHOD-ID. STEPS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LS-N PIC 99.
       PROCEDURE DIVISION RETURNING LS-N.
       MAIN.
           MOVE 42 TO LS-N.
       END METHOD STEPS.
       METHOD-ID. JUMP.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "JUMP".
       END METHOD JUMP.
       END OBJECT.
       END CLASS L1P5K.
      *>--- test
      *> id: l1c15-interface-inherits-not-in-repository
      *> rules: [SR-11.6.3-2]
      *> portable: unverified
      *>---
      *> ISO §2023:11.6.3 SR2 — an INHERITS interface-name-2 that is not in
      *> the REPOSITORY paragraph of the inheriting interface.
      *> Rule: "Interface-name-2 shall be the name of an interface
      *> specified in the REPOSITORY paragraph of this source element."
      *> cite.py: OK  §2023:11.6.3 SR2  (Syntax rules)
      *> L1C15PA is a real interface of the compilation group, but
      *> L1C15PB's REPOSITORY does not specify it (it specifies only
      *> L1C15PC), so the INHERITS FROM L1C15PA violates SR2. Nothing
      *> else is wrong: the INHERITS graph is acyclic and the program
      *> is otherwise legal. Diagnostic COBOL0840 (interface
      *> definition rules; the message names §2023:11.6.3 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C15P.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1C15P.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C15PA.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE L1C15PA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C15PC.
       PROCEDURE DIVISION.
       METHOD-ID. WALK.
       PROCEDURE DIVISION.
       END METHOD WALK.
       END INTERFACE L1C15PC.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C15PB INHERITS FROM L1C15PA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C15PC.
       END INTERFACE L1C15PB.
      *>--- test
      *> id: l1c15-interface-inherits-cyclic
      *> rules: [SR-11.6.3-3]
      *> portable: unverified
      *>---
      *> ISO §2023:11.6.3 SR3 — an interface that inherits, INDIRECTLY, from
      *> itself (L1C15QA -> L1C15QB -> L1C15QA).
      *> Rule: "Interface-name-2 shall not inherit directly or
      *> indirectly from interface-name-1."
      *> cite.py: OK  §2023:11.6.3 SR3  (Syntax rules)
      *> Each INHERITS name is in the inheriting interface's own
      *> REPOSITORY (SR2 satisfied), and neither interface names itself,
      *> so only the indirect cycle is wrong. Diagnostic COBOL2791
      *> with the cycle message head.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C15Q.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1C15Q.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C15QA INHERITS FROM L1C15QB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C15QB.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE L1C15QA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C15QB INHERITS FROM L1C15QA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C15QA.
       PROCEDURE DIVISION.
       METHOD-ID. WALK.
       PROCEDURE DIVISION.
       END METHOD WALK.
       END INTERFACE L1C15QB.
      *>--- test
      *> id: pb6236-skeleton-interface-inherits-conflicting-prototypes
      *> rules: [SR-11.6.3-5]
      *> portable: unverified
      *>---
      *> kb/Work PB6236 - ISO/IEC 1989:2023 section 11.6.3 SR5: "If a
      *> given method-name is inherited from more than one interface,
      *> the method prototype in each inherited interface shall be such
      *> that this interface conforms to all inherited interfaces."
      *>   cite.py: OK  11.6.3 SR5  (Syntax rules)
      *> P6236DC is parameterized (USING T) and nothing expands it.  It
      *> inherits SPEAK from P6236DA (one formal) and from P6236DB (none),
      *> and one method SPEAK cannot conform to both (9.3.8.2.3 rule 1:
      *> the same number of formal parameters).  COBOL2762 on P6236DC,
      *> as for an interface with no USING clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6236DM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6236DM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6236DA.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       LINKAGE SECTION.
       01 X PIC 9.
       PROCEDURE DIVISION USING X.
       END METHOD SPEAK.
       END INTERFACE P6236DA.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6236DB.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE P6236DB.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6236DC INHERITS FROM P6236DA P6236DB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE P6236DA
           INTERFACE P6236DB
           CLASS T.
       END INTERFACE P6236DC.
