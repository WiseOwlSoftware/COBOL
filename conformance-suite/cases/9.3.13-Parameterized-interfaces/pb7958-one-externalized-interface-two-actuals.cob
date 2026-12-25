      *>--- conformance-case
      *> id: pb7958-one-externalized-interface-two-actuals
      *> rules: [GR-9.3.13-p4, 2002-GR-9.3.13-p4, 2014-GR-9.3.13-p4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the general rule
      *>    is a requirement on the source text: the two externalized
      *>    names are written in it", conflict: "the two expansions of
      *>    one parameterized interface with different actual
      *>    parameters, which have one externalized name"}
      *> control: pb7958-one-externalized-interface-two-actuals-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB7958. "If two interfaces expand a parameterized
      *> interface with different actual parameters, they are not the
      *> same interface instance and shall not have the same
      *> externalized interface-name" (2002, 2014 and 2023 9.3.13). IA
      *> and IB are two words of one REPOSITORY paragraph, so no word
      *> is written twice; both externalize "Shared", the one of Elem
      *> and the other of Elem2, and the second is refused. The
      *> conforming twin is
      *> pb7958_interface_expansion_is_its_externalized_name.
       IDENTIFICATION DIVISION.
       CLASS-ID. Elem INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Elem.
       IDENTIFICATION DIVISION.
       CLASS-ID. Elem2 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS Elem2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. Holder USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Say AS "Say".
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE T.
       PROCEDURE DIVISION USING P.
       END METHOD Say.
       END INTERFACE Holder.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Elem
           CLASS Elem2
           INTERFACE Holder
<<         INTERFACE IA AS "Shared" EXPANDS Holder USING Elem
<<         INTERFACE IB AS "Shared" EXPANDS Holder USING Elem2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RA USAGE OBJECT REFERENCE IA.
       01 RB USAGE OBJECT REFERENCE IB.
       PROCEDURE DIVISION.
           SET RA TO NULL
           SET RB TO NULL
           STOP RUN.
       END PROGRAM MAINP.
