      *>--- conformance-case
      *> id: pb1010-declaratives-outside-method-control
      *> rules: [SR-14.2.2-10, 2014-SR-14.2.2-10, 2002-SR-14.1.2-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR10. The control of
      *> pb1010-declaratives-outside-method: the same class with the
      *> declaratives in its method alone, a method definition, where
      *> format 1 may be specified.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1010NM.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM PB1010NM.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1010NO.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ALL.
       END DECLARATIVES.
       S1 SECTION.
       P1.
           CONTINUE.
       END METHOD M1.
       END OBJECT.
       END CLASS PB1010NO.
