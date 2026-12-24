      *>--- conformance-case
      *> id: suite14-raising-interface-of-instances-only
      *> rules: [GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-9,
      *>    2002-GR-9.3.7.1.2-9]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The numbered items
      *>    say what every method of the implementing interface shall
      *>    satisfy, a requirement on the source text"}
      *> control: suite14_raising_factory_of_class
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR9: "the name of an interface implemented by
      *> the factory object of that class, if the RAISING phrase in
      *> interface-1 specifies the FACTORY phrase"
      *> The method of the class raises the factory object of a class
      *> whose instances alone implement the interface.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W6V4A5UA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
       END METHOD W.
       END INTERFACE W6V4A5UA.
       IDENTIFICATION DIVISION.
       CLASS-ID. W6V4A5UX INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W6V4A5UA.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W6V4A5UA.
       PROCEDURE DIVISION.
       METHOD-ID. W.
       PROCEDURE DIVISION.
           DISPLAY "W".
       END METHOD W.
       END OBJECT.
       END CLASS W6V4A5UX.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W6V4A5UI.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE W6V4A5UA.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION RAISING W6V4A5UA.
       END METHOD M1.
       END INTERFACE W6V4A5UI.
       IDENTIFICATION DIVISION.
       CLASS-ID. W6V4A5UK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W6V4A5UI
           CLASS W6V4A5UX.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W6V4A5UI.
       PROCEDURE DIVISION.
<<     METHOD-ID. M1.
       PROCEDURE DIVISION RAISING FACTORY OF W6V4A5UX.
           DISPLAY "M1".
       END METHOD M1.
       END OBJECT.
       END CLASS W6V4A5UK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6V4A5U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W6V4A5UK
           INTERFACE W6V4A5UI
           INTERFACE W6V4A5UA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W6V4A5UK.
       01 R USAGE OBJECT REFERENCE W6V4A5UI.
       01 S USAGE OBJECT REFERENCE W6V4A5UI.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W6V4A5UK "NEW" RETURNING O
           SET R TO O
           SET S TO R
           INVOKE S "M1"
           STOP RUN.
       END PROGRAM W6V4A5U.
