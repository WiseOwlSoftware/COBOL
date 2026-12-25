*>--- conformance-case
*> id: constant_without_global_in_an_instance_definition
*> rules: [SR-13.18.27.3-4, 2014-SR-13.18.27.2-4,
*>    2002-SR-13.16.25.2-4]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.27.3 SR4: "The GLOBAL clause shall not be
*> specified in a factory definition, an instance definition, or
*> a method definition."
*> The control of pb1045-global-constant-in-object: the same
*> program with the violation removed (the entry has no GLOBAL
*> clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C112.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5C112.
       IDENTIFICATION DIVISION.
       CLASS-ID. C5C113.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KC CONSTANT AS 5.
       01 W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS C5C113.
