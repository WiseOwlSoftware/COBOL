*>--- conformance-case
*> id: pb972-raising-override-widens-control
*> rules: [GR-9.3.8.2.3-9, SR-11.7.3-9, SR-9.3.9-p3,
*>    2014-GR-9.3.8.1.2-9, 2014-SR-9.3.9-p3, 2014-SR-11.7.2-9,
*>    2002-GR-9.3.7.1.2-9, 2002-SR-11.6.2-9]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> The control of pb972-raising-override-widens: the method that
      *> overrides raises the class that the overridden method raises.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB972NKE.
       END CLASS PB972NKE.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB972NKB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB972NKE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION RAISING PB972NKE.
           DISPLAY "BASE M".
       END METHOD M.
       END OBJECT.
       END CLASS PB972NKB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB972NKS INHERITS PB972NKB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB972NKB
           CLASS PB972NKE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M OVERRIDE.
       PROCEDURE DIVISION RAISING PB972NKE.
           DISPLAY "SUB M".
       END METHOD M.
       END OBJECT.
       END CLASS PB972NKS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB972NKM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB972NKB
           CLASS PB972NKS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB972NKB.
       PROCEDURE DIVISION.
           INVOKE PB972NKS "NEW" RETURNING O
           INVOKE O "M"
           STOP RUN.
       END PROGRAM PB972NKM.
