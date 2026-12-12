      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c19-object-implements-not-in-class-repository
      *> rules: [SR-11.8.3-1]
      *> portable: unverified
      *>---
      *> ISO §2023:11.8.3 SR1 — the OBJECT paragraph's IMPLEMENTS names an
      *> interface that is not in the class definition's REPOSITORY.
      *> Rule: "Interface-name-1 shall be the name of an interface
      *> specified in the REPOSITORY paragraph of the containing class
      *> definition."
      *> cite.py: OK  §2023:11.8.3 SR1  (Syntax rules)
      *> L1C19M is a real interface of the compilation group and is
      *> declared in the PROGRAM's REPOSITORY, and the object defines a
      *> conforming SPEAK, so the only defect is that the class L1C19N's
      *> own REPOSITORY paragraph (it has none) does not specify L1C19M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C19N
           INTERFACE L1C19M.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1C19L.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C19M.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE L1C19M.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C19N.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C19M.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT SPEAKS".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1C19N.
      *>--- test
      *> id: pb6236-skeleton-implements-missing-method
      *> rules: [SR-11.8.3-2]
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
