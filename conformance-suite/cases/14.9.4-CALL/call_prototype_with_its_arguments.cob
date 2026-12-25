*>--- conformance-case
*> id: call_prototype_with_its_arguments
*> rules: [2002-GR-14.8.4.3-7, 2014-GR-14.9.4.3-7, GR-14.9.4.4-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.4.4 GR7 (§2014:14.9.4.3 GR7, §2002:14.8.4.3 GR7): "If the NESTED phrase is not specified, program-
*> prototype-name-1 is used to determine the characteristics of the called program." The control of call-
*> prototype-with-too-many-arguments: one argument is written.
IDENTIFICATION DIVISION.
PROGRAM-ID. CPACP IS PROTOTYPE.
DATA DIVISION.
LINKAGE SECTION.
01 LA PIC 9(4).
PROCEDURE DIVISION USING LA.
END PROGRAM CPACP.
IDENTIFICATION DIVISION.
PROGRAM-ID. CPACM.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM CPACM.
IDENTIFICATION DIVISION.
PROGRAM-ID. CPACS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    PROGRAM CPACP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(4) VALUE 1.
01 B PIC 9(4) VALUE 2.
PROCEDURE DIVISION.
P1.
    CALL CPACP USING A. *> <<
    GOBACK.
END PROGRAM CPACS.
