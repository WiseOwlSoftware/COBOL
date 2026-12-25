      *>--- conformance-case
      *> id: one-externalized-interface-second-actual-differs
      *> rules: [GR-9.3.13-p4, 2002-GR-9.3.13-p4, 2014-GR-9.3.13-p4]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the general rule
      *>    is a requirement on the source text: the two externalized
      *>    names are written in it"}
      *> control: one-externalized-interface-second-actual-differs-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2002:9.3.13: "If two interfaces expand a parameterized
      *> interface with different actual parameters, they are not the
      *> same interface instance and shall not have the same
      *> externalized interface-name."
      *> IA and IB have the same first actual parameter and
      *> differ in the second alone; both externalize "Shared". The
      *> second is refused. Fails if a compiler compares only the first
      *> actual parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. XIElem INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS XIElem.
       IDENTIFICATION DIVISION.
       CLASS-ID. XIElem2 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS XIElem2.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. XIHolder USING T U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T
           CLASS U.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. Say AS "Say".
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE T.
       01 Q USAGE OBJECT REFERENCE U.
       PROCEDURE DIVISION USING P Q.
       END METHOD Say.
       END INTERFACE XIHolder.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. XIMAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS XIElem
           CLASS XIElem2
           INTERFACE XIHolder
           INTERFACE IA AS "Shared" EXPANDS XIHolder
               USING XIElem XIElem
<<         INTERFACE IB AS "Shared" EXPANDS XIHolder
               USING XIElem XIElem2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RA USAGE OBJECT REFERENCE IA.
       01 RB USAGE OBJECT REFERENCE IB.
       PROCEDURE DIVISION.
           SET RA TO NULL
           SET RB TO NULL
           STOP RUN.
       END PROGRAM XIMAINP.
