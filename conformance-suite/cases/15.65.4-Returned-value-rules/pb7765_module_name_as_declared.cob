      *>--- conformance-case
      *> id: pb7765_module_name_as_declared
      *> rules: [DOC-A.1-135, RV-15.65.4-4, RV-15.65.4-5, RV-15.65.4-7, RV-15.65.4-9]
      *> accept: {from: 2023}
      *> requires: [A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: "it is implementor defined what form of the module
      *> name is returned. The implementor may return the name as
      *> specified in the program-id, function-id, or method-id
      *> paragraph" (§2023:15.65.4 RV4). DOC-A.1-135: a program, a class
      *> and a method are each named as their paragraph declares them.
      *> A mixed-case name with an extended letter (É, U+00C9) shows a
      *> name that was changed to one case, by the edition's mapping or
      *> by the host's. RV7: CURRENT in a method is its class. RV5:
      *> ACTIVATING is the invoking element. RV9: STACK is CURRENT, then
      *> what ACTIVATING returns in each element, then one space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. Pb7765-É-m.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Pb7765-É-c.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE Pb7765-É-c.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "P=[" FUNCTION MODULE-NAME(CURRENT) "]".
           INVOKE Pb7765-É-c "NEW" RETURNING O.
           INVOKE O "show-é-m".
           STOP RUN.
       END PROGRAM Pb7765-É-m.

       IDENTIFICATION DIVISION.
       CLASS-ID. Pb7765-É-c INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. Show-É-m.
       PROCEDURE DIVISION.
       M.
           DISPLAY "C=[" FUNCTION MODULE-NAME(CURRENT) "]".
           DISPLAY "S=[" FUNCTION MODULE-NAME(STACK) "]".
           INVOKE SELF "DEEPER".
       END METHOD Show-É-m.
       METHOD-ID. DEEPER.
       PROCEDURE DIVISION.
       M.
           DISPLAY "A=[" FUNCTION MODULE-NAME(ACTIVATING) "]".
       END METHOD DEEPER.
       END OBJECT.
       END CLASS Pb7765-É-c.
