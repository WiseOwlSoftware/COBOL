*>--- conformance-case
*> id: interface_method_without_a_report_section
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
*> The control of l1m8-report-section-in-interface: the same
*> program with the violation removed (the interface definition
*> has no REPORT SECTION).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C147.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM C5C147.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. C5C148.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       DATA DIVISION.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE C5C148.
