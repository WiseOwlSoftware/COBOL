      *>--- conformance-case
      *> id: suite14-active-class-through-interface-typed
      *> rules: [GR-14.8.3.3-2, 2014-SR-14.8.2.2-2, 2002-SR-14.7.2.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the 2023 text
      *>    states the rule among its general rules of conformance"}
      *> control: suite14_active_class_through_interface
      *> source-format: fixed
      *>---
      *> §2014:14.8.2.2 SR2b3: "described with an interface-name, the
      *> sending object reference is a universal object reference"
      *> The receiver is described with the class whose object is
      *> returned, but the method is invoked through the interface: the
      *> sender is taken as a universal object reference, which a SET
      *> statement does not assign to a typed one.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. W1TWX514I.
       PROCEDURE DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING L.
       END METHOD ME.
       END INTERFACE W1TWX514I.
       IDENTIFICATION DIVISION.
       CLASS-ID. W1TWX514C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE W1TWX514I.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS W1TWX514I.
       PROCEDURE DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING L.
       M-P.
           SET L TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS W1TWX514C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1TWX514.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS W1TWX514C
           INTERFACE W1TWX514I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE W1TWX514C.
       01 I USAGE OBJECT REFERENCE W1TWX514I.
       01 U USAGE OBJECT REFERENCE W1TWX514C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE W1TWX514C "NEW" RETURNING O
           SET I TO O
<<         INVOKE I "ME" RETURNING U
           IF U = O DISPLAY "SAME" ELSE DISPLAY "OTHER" END-IF
           STOP RUN.
       END PROGRAM W1TWX514.
