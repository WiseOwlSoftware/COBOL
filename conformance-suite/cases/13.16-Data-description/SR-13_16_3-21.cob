      *>--- conformance-case
      *> id: SR-13_16_3-21
      *> rules: [SR-13.16.3-21]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR21: the PROPERTY clause shall not be in one
      *> entry with BASED or TYPEDEF. The entry of Amount has PICTURE,
      *> VALUE and PROPERTY, none of them excluded, so the property is
      *> legal: its value is 42 until the program sets it to 7.
      *> Fails if the entry is refused or if the property has no value
      *> or does not take one. The two refusals are tests of their own.
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Amount PIC 9(3) VALUE 42 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MainProg.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY Amount.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Obj USAGE OBJECT REFERENCE Counter.
       01 E-A PIC ZZ9.
       PROCEDURE DIVISION.
           INVOKE Counter "NEW" RETURNING Obj
           MOVE Amount OF Obj TO E-A
           DISPLAY E-A
           MOVE 7 TO Amount OF Obj
           MOVE Amount OF Obj TO E-A
           DISPLAY E-A
           STOP RUN.
       END PROGRAM MainProg.
