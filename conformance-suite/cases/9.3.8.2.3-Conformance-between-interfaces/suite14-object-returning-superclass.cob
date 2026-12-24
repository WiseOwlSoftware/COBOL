      *>--- conformance-case
      *> id: suite14-object-returning-superclass
      *> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5,
      *>    2002-GR-9.3.7.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_object_returning_covariant
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR5c2: "shall be described with the same
      *> class-name or a subclass of that class-name"
      *> The class returns the superclass of the one the interface
      *> names.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WDJXWKMA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE WDJXWKMA.
       IDENTIFICATION DIVISION.
       CLASS-ID. WDJXWKMX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WDJXWKMA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WDJXWKMA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS WDJXWKMX.
       IDENTIFICATION DIVISION.
       CLASS-ID. WDJXWKMY INHERITS FROM WDJXWKMX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WDJXWKMX.
       END CLASS WDJXWKMY.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WDJXWKMI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WDJXWKMY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE WDJXWKMY.
       PROCEDURE DIVISION RETURNING L1.
       END METHOD M1.
       END INTERFACE WDJXWKMI.
       IDENTIFICATION DIVISION.
       CLASS-ID. WDJXWKMK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WDJXWKMI
           CLASS WDJXWKMX.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WDJXWKMI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE WDJXWKMX.
       PROCEDURE DIVISION RETURNING L1.
           DISPLAY "M1"
           SET L1 TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS WDJXWKMK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WDJXWKM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WDJXWKMK
           INTERFACE WDJXWKMI
           CLASS WDJXWKMY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WDJXWKMK.
       01 R USAGE OBJECT REFERENCE WDJXWKMI.
       01 S USAGE OBJECT REFERENCE WDJXWKMI.
       01 V1 USAGE OBJECT REFERENCE WDJXWKMY.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WDJXWKMK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" RETURNING V1
           STOP RUN.
       END PROGRAM WDJXWKM.
