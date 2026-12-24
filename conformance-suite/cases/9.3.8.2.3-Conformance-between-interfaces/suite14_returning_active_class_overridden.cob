      *>--- conformance-case
      *> id: suite14_returning_active_class_overridden
      *> rules: [GR-9.3.8.2.3-5, 2014-GR-9.3.8.1.2-5,
      *>    2002-GR-9.3.7.1.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:9.3.8.1.2 GR5d: "the corresponding returning item in
      *> interface-1 is described with the ACTIVE-CLASS phrase, and the
      *> presence or absence of the FACTORY phrase is the same"
      *> The overriding method returns an object reference with
      *> ACTIVE-CLASS as the overridden one does. The control of the
      *> cases in which it does not.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1TP36J5G INHERITS FROM BASE.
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
       END CLASS W1TP36J5G.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1TP36J5H INHERITS FROM W1TP36J5G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1TP36J5G.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. KIN OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING L.
           DISPLAY "H"
           SET L TO NULL.
       END METHOD KIN.
       END OBJECT.
       END CLASS W1TP36J5H.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1TP36J5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1TP36J5H.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1TP36J5H.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1TP36J5H "NEW" RETURNING O
           IF O NOT = NULL DISPLAY "CREATED" END-IF
           STOP RUN.
       END PROGRAM W1TP36J5.
