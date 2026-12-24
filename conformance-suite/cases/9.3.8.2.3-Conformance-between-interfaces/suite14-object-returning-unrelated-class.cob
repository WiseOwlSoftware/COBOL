      *>--- conformance-case
      *> id: suite14-object-returning-unrelated-class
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
      *> The class returns a class that is no subclass of the one the
      *> interface names.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WHEJHCCA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE WHEJHCCA.
       IDENTIFICATION DIVISION.
       CLASS-ID. WHEJHCCX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WHEJHCCA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WHEJHCCA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS WHEJHCCX.
       IDENTIFICATION DIVISION.
       CLASS-ID. WHEJHCCZ INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS WHEJHCCZ.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. WHEJHCCI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WHEJHCCX.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE WHEJHCCX.
       PROCEDURE DIVISION RETURNING L1.
       END METHOD M1.
       END INTERFACE WHEJHCCI.
       IDENTIFICATION DIVISION.
       CLASS-ID. WHEJHCCK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE WHEJHCCI
           CLASS WHEJHCCZ.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS WHEJHCCI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE WHEJHCCZ.
       PROCEDURE DIVISION RETURNING L1.
           DISPLAY "M1"
           SET L1 TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS WHEJHCCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WHEJHCC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS WHEJHCCK
           INTERFACE WHEJHCCI
           CLASS WHEJHCCX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE WHEJHCCK.
       01 R USAGE OBJECT REFERENCE WHEJHCCI.
       01 S USAGE OBJECT REFERENCE WHEJHCCI.
       01 V1 USAGE OBJECT REFERENCE WHEJHCCX.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE WHEJHCCK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" RETURNING V1
           STOP RUN.
       END PROGRAM WHEJHCC.
