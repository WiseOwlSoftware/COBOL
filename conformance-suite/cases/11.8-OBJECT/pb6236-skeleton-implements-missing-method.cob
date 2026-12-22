      *>--- conformance-case
      *> id: pb6236-skeleton-implements-missing-method
      *> rules: [SR-11.8.3-2, 2014-GR-9.3.8.1.2-p1, 2014-SR-11.8.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6236 - ISO/IEC 1989:2023 section 11.8.3 SR2: "Each
      *> method prototype in each implemented interface shall be such
      *> that the object interface of this class conforms to all
      *> implemented interfaces."  A syntax rule of the class definition
      *> text, a parameterized class's included, whether or not anything
      *> expands it (kb/Work PB2051).
      *>   cite.py: OK  11.8.3 SR2  (Syntax rules)
      *> P6236AI declares the method prototype SPEAK.  The parameterized,
      *> unexpanded P6236AS (USING T) writes OBJECT IMPLEMENTS P6236AI
      *> and defines no method SPEAK and inherits none from BASE, so
      *> its object interface does not conform (COBOL0841), as it does
      *> not in a class with no USING clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6236AM.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM P6236AM.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. P6236AI.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE P6236AI.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6236AS INHERITS FROM BASE USING T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS T
           INTERFACE P6236AI.
       IDENTIFICATION DIVISION.
       OBJECT.
       IMPLEMENTS P6236AI.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS P6236AS.
