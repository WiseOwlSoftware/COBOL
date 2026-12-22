      *>--- conformance-case
      *> id: pb7806-parameter-name-as-condition-name
      *> rules: [GR-11.3.4-6, 2002-GR-11.2.3-6, 2014-GR-11.3.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO GR6 of the CLASS-ID paragraph (2002 11.2.3, 2014 11.3.3,
      *> 2023 11.3.4): a parameter-name may be specified within the
      *> class definition only where a class-name or an interface-name
      *> is permitted. The level 88 entry declares T a condition-name.
      *> pb759_parameterized_class uses the parameter as a class-name.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7806C USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X.
          88 T VALUE "A".
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD M.
       END OBJECT.
       END CLASS PB7806C.
