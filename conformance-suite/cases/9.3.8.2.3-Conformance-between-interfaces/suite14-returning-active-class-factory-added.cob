      *>--- conformance-case
      *> id: suite14-returning-active-class-factory-added
      *> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5,
      *>    2002-GR-9.3.7.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the overriding class shall satisfy,
      *>    a requirement on the source text"}
      *> control: suite14_returning_active_class_overridden
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR5d: "the corresponding returning item in
      *> interface-1 is described with the ACTIVE-CLASS phrase, and the
      *> presence or absence of the FACTORY phrase is the same"
      *> Only the overriding method writes FACTORY.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1P6DCMXG INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. KIN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING L.
           DISPLAY "G"
           SET L TO NULL.
       END METHOD KIN.
       END OBJECT.
       END CLASS W1P6DCMXG.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1P6DCMXH INHERITS FROM W1P6DCMXG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1P6DCMXG.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. KIN OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING L.
           DISPLAY "H"
           SET L TO NULL.
       END METHOD KIN.
       END OBJECT.
       END CLASS W1P6DCMXH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1P6DCMX.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1P6DCMXH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1P6DCMXH.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1P6DCMXH "NEW" RETURNING O
           IF O NOT = NULL DISPLAY "CREATED" END-IF
           STOP RUN.
       END PROGRAM W1P6DCMX.
