*>--- conformance-case
*> id: pb1045-global-constant-in-object
*> rules: [SR-13.18.27.3-4, 2014-SR-13.18.27.2-4,
*>    2002-SR-13.16.25.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: constant_without_global_in_an_instance_definition
*> source-format: free
*>---
      *> kb/Work PB1045 - a constant entry is one of the entries the GLOBAL clause may be written in
      *> (ISO §2023:13.18.27.3 SR1a "A constant entry."), and an instance definition may carry none of them:
      *> ISO §2023:13.18.27.3 SR4 "The GLOBAL clause shall not be specified in a factory definition, an
      *> instance definition, or a method definition." This constant entry in the OBJECT paragraph's
      *> working storage compiled clean, because the class arm asked only the bound files, reports and
      *> level-1 data items. (OO and the constant entry are both COBOL-2002; hence these editions.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5M001.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5M001.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1045K.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 KC CONSTANT IS GLOBAL AS 5. *> <<
       01 W PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           GOBACK.
       END METHOD M.
       END OBJECT.
       END CLASS PB1045K.
