      *>--- conformance-case
      *> id: final-method-of-the-second-superclass
      *> rules: [SR-11.3.3-6, 2014-SR-11.3.2-6, 2002-SR-11.2.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5580-final-inherited-twice-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2023:11.3.3 SR6: "If two or more different methods with the
      *> same name are inherited, none of them may be specified with the
      *> FINAL clause." P58GC inherits the M1 of P58GA and the M1 of
      *> P58GB, and the second one has the clause.
      *> Fails if only the first method found of the name is looked at.
       IDENTIFICATION DIVISION.
       CLASS-ID. P58GA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "A-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS P58GA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58GB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1 FINAL.
       PROCEDURE DIVISION.
           DISPLAY "B-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS P58GB.

       IDENTIFICATION DIVISION.
<<     CLASS-ID. P58GC INHERITS FROM P58GA P58GB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58GA
           CLASS P58GB.
       END CLASS P58GC.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P58GM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM P58GM.
