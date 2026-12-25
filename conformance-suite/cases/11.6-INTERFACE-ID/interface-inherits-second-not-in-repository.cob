      *>--- conformance-case
      *> id: interface-inherits-second-not-in-repository
      *> rules: [2002-SR-11.5.2-2, 2014-SR-11.6.2-2, SR-11.6.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: interface-inherits-second-not-in-repository-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.6.3 SR2 (§2014:11.6.2 SR2, §2002:11.5.2 SR2):
      *> "Interface-name-2 shall be the name of an interface specified
      *> in the REPOSITORY paragraph of this source element." ISRC
      *> inherits from ISRA and ISRB, and its REPOSITORY paragraph
      *> specifies ISRA only. Fails if only the first name of the list
      *> is looked up.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISRA.
       PROCEDURE DIVISION.
       METHOD-ID. MA.
       PROCEDURE DIVISION.
       END METHOD MA.
       END INTERFACE ISRA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. ISRB.
       PROCEDURE DIVISION.
       METHOD-ID. MB.
       PROCEDURE DIVISION.
       END METHOD MB.
       END INTERFACE ISRB.
       IDENTIFICATION DIVISION.
<<     INTERFACE-ID. ISRC INHERITS FROM ISRA ISRB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE ISRA.
       END INTERFACE ISRC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ISRP.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ISRP.
