      *>--- conformance-case
      *> id: 2014-SR-14_9_31_2-3-3
      *> rules: [2014-SR-14.9.31.2-3, 2002-SR-14.8.31.2-3,
      *>    SR-14.9.33.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_31_2-3-3-control
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.9.31.2 SR3 (§2002:14.8.31.2 SR3, §2023:14.9.33.3 SR3):
      *> procedure-name-1 of a RESUME statement is a procedure of the
      *> nondeclarative portion of the same function, method, or
      *> program.
      *> H2 is a procedure of the declaratives of this method.
       IDENTIFICATION DIVISION.
       CLASS-ID. SR3MC.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MM.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H1.
           DISPLAY "H"
<<         RESUME AT H2.
       H2.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "M1".
       M2.
           GOBACK.
       END METHOD MM.
       END FACTORY.
       END CLASS SR3MC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3MR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SR3MC.
       PROCEDURE DIVISION.
       P1.
           INVOKE SR3MC "MM"
           STOP RUN.
       END PROGRAM SR3MR.
