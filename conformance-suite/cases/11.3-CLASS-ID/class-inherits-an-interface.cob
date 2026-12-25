      *>--- conformance-case
      *> id: class-inherits-an-interface
      *> rules: [2002-SR-11.2.2-2, 2014-SR-11.3.2-2, SR-11.3.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: class-inherits-an-interface-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.3.3 SR2: "Object-class-name-2 shall be the name of a
      *> class specified in the REPOSITORY paragraph of this source
      *> element." (§2014:11.3.2 SR2 and §2002:11.2.2 SR2 say it of
      *> class-name-2.) The name is in the REPOSITORY paragraph, and it
      *> is the name of an interface. Fails if the name is looked up
      *> among all names of the paragraph, whatever they name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CIIM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM CIIM.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. CIIA.
       END INTERFACE CIIA.
       IDENTIFICATION DIVISION.
<<     CLASS-ID. CIIC INHERITS FROM CIIA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE CIIA.
       END CLASS CIIC.
