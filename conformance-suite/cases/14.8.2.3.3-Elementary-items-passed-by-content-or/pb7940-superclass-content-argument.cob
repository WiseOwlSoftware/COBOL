      *>--- conformance-case
      *> id: pb7940-superclass-content-argument
      *> rules: [SR-14.8.2.3.3-p2, 2014-SR-14.8.1.2.2-p2,
      *>    2002-SR-14.7.1.2.2-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7940. The refusal beside
      *> pb7940_object_reference_content_and_value: the same pair the
      *> other way round. A SET of a subclass reference from a
      *> superclass one is not valid (the class of the sender "shall
      *> reference the same class or a subclass of the class
      *> specified in the description of" the receiver), so the BY
      *> CONTENT argument B does not conform to the formal parameter L
      *> (2023 14.8.2.3.3, 2014 14.8.1.2.2, 2002 14.7.1.2.2).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7940RB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB7940RB.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7940RD INHERITS FROM PB7940RB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7940RB.
       END CLASS PB7940RD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7940RB CLASS PB7940RD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B USAGE OBJECT REFERENCE PB7940RB.
       PROCEDURE DIVISION.
       M-P.
           CALL "PB7940RS" AS NESTED USING BY CONTENT B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7940RS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE PB7940RD.
       PROCEDURE DIVISION USING L.
       S-P.
           DISPLAY "IN PB7940RS" GOBACK.
       END PROGRAM PB7940RS.
       END PROGRAM PB7940R.
