      *>--- conformance-case
      *> id: interface-inherits-itself-through-second-name
      *> rules: [2002-SR-11.5.2-3, 2014-SR-11.6.2-3, SR-11.6.3-3]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the two
      *>    interfaces, each of which inherits from itself through the
      *>    other"}
      *> control: interface-inherits-itself-through-second-name-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.6.3 SR3 (§2014:11.6.2 SR3, §2002:11.5.2 SR3):
      *> "Interface-name-2 shall not inherit directly or indirectly
      *> from interface-name-1." ICSX inherits from ICSA and ICSY, and
      *> ICSY inherits from ICSA and ICSX. Fails if the search for a
      *> cycle follows only the first name of each INHERITS phrase.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ICSA.
       END INTERFACE ICSA.
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. ICSX INHERITS FROM ICSA ICSY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ICSA
           INTERFACE ICSY.
       END INTERFACE ICSX.
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. ICSY INHERITS FROM ICSA ICSX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ICSA
           INTERFACE ICSX.
       END INTERFACE ICSY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ICSP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ICSP.
