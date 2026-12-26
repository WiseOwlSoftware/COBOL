*>--- conformance-case
*> id: methods_without_procedure_division
*> rules: [FMT-10.6.1, 2014-FMT-10.6.1, 2002-FMT-10.5.1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:10.6.1 (§2014:10.6.1, §2002:10.5.1) prints the procedure division
*> of a method-definition in brackets, also for a method of a class. The
*> factory method NOPF and the object method NOPO have none. When "there
*> are no procedure division statements in a program, function, or method",
*> an implicit GOBACK statement is executed (§2023:14.6.3, §2014:14.6.3,
*> §2002:14.5.3), so each INVOKE returns and the next line is displayed.
*> Fails if a compiler lets only the prototypes of an interface leave the
*> procedure division out.
IDENTIFICATION DIVISION.
CLASS-ID. MWPDC INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. NOPF.
END METHOD NOPF.
END FACTORY.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. NOPO.
END METHOD NOPO.
END OBJECT.
END CLASS MWPDC.
IDENTIFICATION DIVISION.
PROGRAM-ID. MWPDMAIN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS MWPDC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 O USAGE OBJECT REFERENCE MWPDC.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "START"
    INVOKE MWPDC "NOPF"
    DISPLAY "BACK FROM FACTORY METHOD"
    INVOKE MWPDC "NEW" RETURNING O
    INVOKE O "NOPO"
    DISPLAY "BACK FROM OBJECT METHOD"
    STOP RUN.
END PROGRAM MWPDMAIN.
