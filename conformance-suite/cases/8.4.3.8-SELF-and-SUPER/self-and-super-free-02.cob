*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: oo_super
*> rules: [SR-8.4.3.8.3-6]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:8.4.3.8 (SUPER) — an override calls the base class's version via INVOKE SUPER. DOG.SPEAK
      *> overrides ANIMAL.SPEAK, first INVOKE SUPER "SPEAK" (the base runs, prints ANIMAL) then prints DOG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OOSUP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL
           CLASS DOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE DOG.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE DOG "NEW" RETURNING D.
           INVOKE D "SPEAK".
           GOBACK.
       END PROGRAM OOSUP.
       IDENTIFICATION DIVISION.
       CLASS-ID. ANIMAL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "ANIMAL".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       CLASS-ID. DOG INHERITS FROM ANIMAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ANIMAL.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SUPER "SPEAK".
           DISPLAY "DOG".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS DOG.
*>--- test
*> id: pb389-only-receiver-self-sender
*> rules: [SR-8.4.3.8.3-7, SR-14.9.39.3-12]
*> portable: unverified
*>---
      *> ISO §2023:14.9.39.3 syntax rule 12 c)1.: with identifier-3 described with an
      *> object-class-name and identifier-4 "the predefined object reference SELF", "the data
      *> item referenced by identifier-3 shall not be described with the ONLY phrase."  SELF
      *> is the object that the containing method was invoked on (§2023:8.4.3.8), whose class may
      *> be a SUBCLASS of the class the method is written in — exactly what an ONLY receiver
      *> may not hold (§2023:13.18.60.4 GR22d.2.b.).  c)2.'s subclass leg WITHOUT ONLY is
      *> exercised positively in conformance-suite/cases/9.3.6-Method-invocation/pb389_object_reference_descriptor.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB389N8.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB389N8.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB389N8C.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. MK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 CO USAGE OBJECT REFERENCE PB389N8C ONLY.
       PROCEDURE DIVISION.
       MAIN.
           SET CO TO SELF.
       END METHOD MK.
       END OBJECT.
       END CLASS PB389N8C.
