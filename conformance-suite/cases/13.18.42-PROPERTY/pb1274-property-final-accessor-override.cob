      *>--- conformance-case
      *> id: pb1274-property-final-accessor-override
      *> rules: [GR-13.18.42.4-3, 2002-GR-13.16.40.3-3,
      *>    2014-GR-13.18.42.3-3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "11.7.3 SR3:
      *>    the method that an OVERRIDE method overrides shall not be
      *>    FINAL"}
      *> control: property_accessor_overridden_without_final
      *> source-format: fixed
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
       CLASS-ID. PB1274FB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY IS FINAL.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1274FB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274FS INHERITS FROM PB1274FB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1274FB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. GET PROPERTY N OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9.
       PROCEDURE DIVISION RETURNING LK.
       MAIN.
           MOVE 9 TO LK.
       END METHOD.
       END OBJECT.
       END CLASS PB1274FS.
