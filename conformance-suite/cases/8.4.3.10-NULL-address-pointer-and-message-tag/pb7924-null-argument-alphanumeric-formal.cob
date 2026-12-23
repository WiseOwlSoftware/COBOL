      *>--- conformance-case
      *> id: pb7924-null-argument-alphanumeric-formal
      *> rules: [SR-8.4.3.10.3-1, 2002-SR-8.4.2.10.2-1]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7924-null-argument-of-an-invocation.
      *> The formal parameter is alphanumeric, and NULL is of class
      *> pointer or object, so the argument does not conform
      *> (ISO §2023:14.8.2.3.3 rule 2).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7924KB.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TKALP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC X(4).
       01  R PIC X(4).
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE A TO R.
       END METHOD TKALP.
       END FACTORY.
       END CLASS PB7924KB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7924PB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7924KB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K USAGE OBJECT REFERENCE FACTORY OF PB7924KB.
       01  R PIC X(4).
       PROCEDURE DIVISION.
           SET K TO PB7924KB
           INVOKE K "TKALP" USING BY CONTENT NULL RETURNING R
           DISPLAY R
           STOP RUN.
       END PROGRAM PB7924PB.
