      *>--- conformance-case
      *> id: 2002-SR-8_4_5_4-p2-control
      *> rules: [2002-SR-8.4.5.4-p2, 2014-SR-8.4.5.4-p2, SR-8.4.6.5-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-8_4_5_4-p2: the two methods of the
      *> factory object have different names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02C454C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S02C454K.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S02C454K "M1".
           STOP RUN.
       END PROGRAM S02C454C.
       IDENTIFICATION DIVISION.
       CLASS-ID. S02C454K.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       M1-P.
           DISPLAY "FROM M1".
       END METHOD M1.
       METHOD-ID. M2. PROCEDURE DIVISION. END METHOD M2.
       END FACTORY.
       END CLASS S02C454K.
