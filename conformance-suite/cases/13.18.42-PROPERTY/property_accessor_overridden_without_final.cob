      *>--- conformance-case
      *> id: property_accessor_overridden_without_final
      *> rules: [2002-GR-13.16.40.3-3, 2014-GR-13.18.42.3-3,
      *>    GR-13.18.42.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
             IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1274ND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1274NS
           PROPERTY N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE OBJECT REFERENCE PB1274NS.
       01  X PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB1274NS "NEW" RETURNING A
           MOVE N OF A TO X
           DISPLAY X
           STOP RUN.
       END PROGRAM PB1274ND.
*>---
      *> §2023:13.18.42.4 GR3: with the FINAL phrase, the methods that
      *> the PROPERTY clause defines "shall include the FINAL phrase in
      *> their METHOD-ID paragraphs". §2023:11.7.3 SR3: a method with
      *> the OVERRIDE phrase has one of the same signature in the
      *> superclass, which "shall not be defined with the FINAL clause".
      *> The GET method of property N is defined by a PROPERTY clause
      *> with FINAL; the subclass overrides it.
      *> §2014:13.18.42.3 GR3 and §2002:13.16.40.3 GR3 are the same.
      *> Fails if the override is accepted: FINAL would then have no
      *> effect.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274NB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1274NB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274NS INHERITS FROM PB1274NB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1274NB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY N OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9.
       PROCEDURE DIVISION RETURNING LK.
       MAIN.
           MOVE 9 TO LK.
       END METHOD.
       END OBJECT.
       END CLASS PB1274NS.
