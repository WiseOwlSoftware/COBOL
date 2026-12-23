      *>--- conformance-case
      *> id: pb6235-skeleton-redefines-without-override
      *> rules: [SR-11.7.3-4, 2014-SR-11.7.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6235 - ISO/IEC 1989:2023 section 11.7.3 SR4: "If the
      *> OVERRIDE phrase is not specified: a) if this method definition
      *> is contained in a class definition, no inherited method shall
      *> have the same method resolution signature as the method
      *> declared by this method definition".
      *>   cite.py: OK  11.7.3 SR4  (Syntax rules)
      *> P6235CB defines SAY; the
      *> parameterized, unexpanded P6235CS (USING T) inherits from it
      *> and defines SAY with no OVERRIDE phrase.  COBOL0837 on the
      *> METHOD-ID, as in a class with no USING clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6235CM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6235CM.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235CB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "BASE".
       END METHOD SAY.
       END OBJECT.
       END CLASS P6235CB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235CS INHERITS FROM P6235CB USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6235CB
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "SKELETON".
       END METHOD SAY.
       END OBJECT.
       END CLASS P6235CS.
