*>--- conformance-case
*> id: pb972-raising-override-widens
*> rules: [GR-9.3.8.2.3-9, SR-11.7.3-9, SR-9.3.9-p3,
*>    2014-GR-9.3.8.1.2-9, 2014-SR-9.3.9-p3, 2014-SR-11.7.2-9,
*>    2002-GR-9.3.7.1.2-9, 2002-SR-11.6.2-9]
*> flag: {kind: syntax, at: {from: 2002}, why: "the conformance rules
*>    between interfaces are among those the warning mechanism checks
*>    (§2023:4.2.2)"}
*> control: pb972-raising-override-widens-control
*> source-format: free
*>---
      *> ISO 9.3.8.2.3 rule 9: "If the RAISING phrase is specified in the
      *> procedure division header of the method in interface-1, the
      *> corresponding method in interface-2 specifies the RAISING phrase
      *> following these rules" - the OVERRIDE arm. 11.7.3 SR9 holds an
      *> overriding method's header to 9.3.8.2.3 with the override as
      *> interface-1: PB972NDS's M raises FACTORY OF PB972NDE where the
      *> overridden M lists PB972NDE WITHOUT the FACTORY phrase - rule 9
      *> b) requires "the FACTORY phrase if and only if the RAISING phrase
      *> in interface-1 specifies the FACTORY phrase".
      *> M has the signature of the inherited method, so no other rule is
      *> broken. §2023:9.3.9: "The interface of a subclass shall always
      *> conform to the interface of the inherited classes".
       IDENTIFICATION DIVISION.
       CLASS-ID. PB972NDE.
       END CLASS PB972NDE.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB972NDB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB972NDE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION RAISING PB972NDE.
           DISPLAY "BASE M".
       END METHOD M.
       END OBJECT.
       END CLASS PB972NDB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB972NDS INHERITS PB972NDB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB972NDB
           CLASS PB972NDE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE. *> <<
       PROCEDURE DIVISION RAISING FACTORY OF PB972NDE.
           DISPLAY "SUB M".
       END METHOD M.
       END OBJECT.
       END CLASS PB972NDS.
