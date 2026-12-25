*>--- conformance-case
*> id: method_without_a_report_section
*> rules: [SR-13.8.3-1, 2014-SR-13.8.2-1, 2002-SR-13.7.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.8.3 SR1: "The report section may be specified in a
*> function definition or a program definition. Within a class
*> definition, the report section may be specified only in a
*> factory definition or an instance definition, but not in a
*> method definition. The report section shall not be specified
*> within an interface definition."
*> The control of l1m8-report-section-in-method: the same program
*> with the violation removed (the method has no REPORT SECTION).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C145.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS C5C146.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE C5C146.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE C5C146 "NEW" RETURNING O.
           INVOKE O "RUNM".
           STOP RUN.
       END PROGRAM C5C145.

       IDENTIFICATION DIVISION.
       CLASS-ID. C5C146 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RUNM.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-M.
           CONTINUE.
       END METHOD RUNM.
       END OBJECT.
       END CLASS C5C146.
