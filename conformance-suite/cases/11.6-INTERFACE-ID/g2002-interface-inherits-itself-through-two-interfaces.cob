      *>--- conformance-case
      *> id: g2002-interface-inherits-itself-through-two-interfaces
      *> rules: [SR-11.6.3-3, 2014-SR-11.6.2-3, 2002-SR-11.5.2-3]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the three
      *>    interfaces of the cycle, each of which inherits from itself
      *>    through the other two"}
      *> control: g2002-interface-inherits-itself-through-two-interfaces-control
      *> source-format: fixed
      *>---
      *> §2023:11.6.3 SR3 - "Interface-name-2 shall not inherit directly
      *> or indirectly from interface-name-1": CYIFB, from which CYIFA
      *> inherits, inherits from CYIFA through CYIFC.
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. CYIFAB INHERITS FROM CYIFBB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE CYIFBB.
       END INTERFACE CYIFAB.
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. CYIFBB INHERITS FROM CYIFCB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE CYIFCB.
       END INTERFACE CYIFBB.
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. CYIFCB INHERITS FROM CYIFAB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE CYIFAB.
       END INTERFACE CYIFCB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CYIFMB.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM CYIFMB.
