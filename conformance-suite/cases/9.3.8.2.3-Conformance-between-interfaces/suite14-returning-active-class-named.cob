      *>--- conformance-case
      *> id: suite14-returning-active-class-named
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
      *> The overriding method names its own class in place of
      *> ACTIVE-CLASS.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1ABVBWQG INHERITS FROM BASE.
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
       END CLASS W1ABVBWQG.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1ABVBWQH INHERITS FROM W1ABVBWQG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1ABVBWQG
           CLASS W1ABVBWQH.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. KIN OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE W1ABVBWQH.
       PROCEDURE DIVISION RETURNING L.
           DISPLAY "H"
           SET L TO NULL.
       END METHOD KIN.
       END OBJECT.
       END CLASS W1ABVBWQH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1ABVBWQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1ABVBWQH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1ABVBWQH.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1ABVBWQH "NEW" RETURNING O
           IF O NOT = NULL DISPLAY "CREATED" END-IF
           STOP RUN.
       END PROGRAM W1ABVBWQ.
