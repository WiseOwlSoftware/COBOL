      *>--- conformance-case
      *> id: l1c15-interface-inherits-not-in-repository
      *> rules: [SR-11.6.3-2, SR-8.4.6.4-p3, 2014-SR-11.6.2-2,
      *>    2002-SR-11.5.2-2, 2002-SR-8.4.5.3-p3, 2014-SR-8.4.5.3-p3,
      *>    2002-GR-12.2.7.3-7, 2014-GR-12.3.7.3-7, GR-12.3.8.4-7]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the scope of an
      *>    interface-name is a matter of the source text: outside it
      *>    the name is not defined"}
      *> control: l1c15-interface-inherits-not-in-repository-control
      *> source-format: fixed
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
<<     INTERFACE-ID. L1C15PB INHERITS FROM L1C15PA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C15PC.
       END INTERFACE L1C15PB.
