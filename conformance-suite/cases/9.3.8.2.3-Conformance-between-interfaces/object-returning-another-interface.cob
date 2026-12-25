      *>--- conformance-case
      *> id: object-returning-another-interface
      *> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5,
      *>    2002-GR-9.3.7.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_object_returning_covariant
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR5b (§2023:9.3.8.2.3, §2002:9.3.7.1.2 the
      *> same): "an object reference described with an interface-name
      *> that identifies int-r or an interface described with an
      *> INHERITS clause that references int-r"
      *> The class returns a reference of an interface that is neither.
      *> Fails if any interface-name is taken for the one asked for.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RETOTIFA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE RETOTIFA.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RETOTIFZ.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE RETOTIFZ.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. RETOTIFI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE RETOTIFA.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE RETOTIFA.
       PROCEDURE DIVISION RETURNING L1.
       END METHOD M1.
       END INTERFACE RETOTIFI.
       IDENTIFICATION DIVISION.
       CLASS-ID. RETOTIFK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE RETOTIFI
           INTERFACE RETOTIFZ.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS RETOTIFI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 USAGE OBJECT REFERENCE RETOTIFZ.
       PROCEDURE DIVISION RETURNING L1.
           DISPLAY "M1"
           SET L1 TO NULL.
       END METHOD M1.
       END OBJECT.
       END CLASS RETOTIFK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETOTIF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS RETOTIFK
           INTERFACE RETOTIFI
           INTERFACE RETOTIFA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE RETOTIFK.
       01 R USAGE OBJECT REFERENCE RETOTIFI.
       01 S USAGE OBJECT REFERENCE RETOTIFI.
       01 V1 USAGE OBJECT REFERENCE RETOTIFA.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE RETOTIFK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1" RETURNING V1
           STOP RUN.
       END PROGRAM RETOTIF.
