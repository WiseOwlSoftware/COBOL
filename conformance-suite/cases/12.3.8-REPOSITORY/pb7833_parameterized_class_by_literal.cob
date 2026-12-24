      *>--- conformance-case
      *> id: pb7833_parameterized_class_by_literal
      *> rules: [SR-12.3.8.3-6, SR-12.3.8.3-4, 2014-SR-12.3.7.2-6,
      *>    2014-SR-12.3.7.2-4, 2002-SR-12.2.7.2-6, 2002-SR-12.2.7.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7833. §2023:12.3.8.3 SR6 (§2014:12.3.7.2,
      *> §2002:12.2.7.2): "If literal-1 is specified, there shall be
      *> information in the external repository for the class
      *> literal-1." The literal "PB7833X2" is the externalized name of
      *> the parameterized class PB7833K2, so the word PB7833OW names
      *> that class (GR2), and the EXPANDS phrase that names PB7833OW,
      *> "defined in the same REPOSITORY paragraph" (SR4), expands it.
      *> Its factory method displays SAID.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7833K2 AS "PB7833X2" INHERITS FROM BASE USING PRM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PRM.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. SAYIU.
       PROCEDURE DIVISION.
           DISPLAY "SAID".
       END METHOD SAYIU.
       END FACTORY.
       END CLASS PB7833K2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7833M5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB7833OW AS "PB7833X2"
           CLASS PB7833XK EXPANDS PB7833OW USING BASE.
       PROCEDURE DIVISION.
           INVOKE PB7833XK "SAYIU"
           STOP RUN.
       END PROGRAM PB7833M5.
