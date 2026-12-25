      *>--- conformance-case
      *> id: pb5580-final-inherited-twice
      *> rules: [2002-SR-11.2.2-6, SR-11.3.3-6, 2014-SR-11.3.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5580-final-inherited-twice-control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> kb/Work PB5580 - 2002 11.2.2 SR6, first sentence: "If two or
      *> more different methods with the same name are inherited, none
      *> of them may be specified with the FINAL clause." P58FC inherits
      *> P58FA's M1 (FINAL) and P58FB's M1, two DIFFERENT methods of one
      *> name. The legal second sentence (one FINAL method reached
      *> through two intermediates) is the accepted
      *> pb5580_multiple_inheritance (A TAG FINAL).
       IDENTIFICATION DIVISION.
       CLASS-ID. P58FA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1 FINAL.
       PROCEDURE DIVISION.
           DISPLAY "A-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS P58FA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58FB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           DISPLAY "B-M1".
       END METHOD M1.
       END OBJECT.
       END CLASS P58FB.

       IDENTIFICATION DIVISION.
<<     CLASS-ID. P58FC INHERITS FROM P58FA P58FB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58FA
           CLASS P58FB.
       END CLASS P58FC.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P58FM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN".
           STOP RUN.
       END PROGRAM P58FM.
