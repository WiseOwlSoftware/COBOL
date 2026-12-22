      *>--- conformance-case
      *> id: pb6235-skeleton-override-no-superclass-method
      *> rules: [SR-11.7.3-3, 2014-SR-11.7.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6235 - ISO/IEC 1989:2023 section 11.7.3 SR3: "If the
      *> OVERRIDE phrase is specified, there shall be a method with the
      *> same method resolution signature as the method declared by this
      *> method definition defined in a superclass."  A syntax rule of
      *> every method definition, a parameterized class's included,
      *> whether or not anything expands the class (9.3.12; the
      *> definition binds as itself, kb/Work PB2051).
      *>   cite.py: OK  11.7.3 SR3  (Syntax rules)
      *> P6235A is parameterized (USING T) and nothing writes EXPANDS
      *> P6235A.  Its only superclass is BASE, which defines no method
      *> ZZQ, so ZZQ OVERRIDE violates SR3 and nothing else.  The class
      *> is refused on the ZZQ METHOD-ID, as it is without USING T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6235AM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6235AM.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6235A INHERITS FROM BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ZZQ OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "ZZQ".
       END METHOD ZZQ.
       END OBJECT.
       END CLASS P6235A.
