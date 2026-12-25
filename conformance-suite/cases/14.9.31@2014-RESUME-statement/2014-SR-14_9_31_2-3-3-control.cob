      *>--- conformance-case
      *> id: 2014-SR-14_9_31_2-3-3-control
      *> rules: [2014-SR-14.9.31.2-3, 2002-SR-14.8.31.2-3,
      *>    SR-14.9.33.3-3]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-14_9_31_2-3-3:
      *> the same source with a RESUME to M2, a procedure of the
      *> nondeclarative portion.
       IDENTIFICATION DIVISION.
       CLASS-ID. SR3MCC.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. MM.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
       H1.
           DISPLAY "H"
           RESUME AT M2.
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
       END CLASS SR3MCC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3MRC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SR3MCC.
       PROCEDURE DIVISION.
       P1.
           INVOKE SR3MCC "MM"
           STOP RUN.
       END PROGRAM SR3MRC.
