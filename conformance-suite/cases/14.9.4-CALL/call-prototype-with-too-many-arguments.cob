*>--- conformance-case
*> id: call-prototype-with-too-many-arguments
*> rules: [2002-GR-14.8.4.3-7, 2014-GR-14.9.4.3-7, GR-14.9.4.4-7]
*> flag: {kind: syntax, at: {from: 2002}, why: "The general rule says that the prototype gives the characteristics that the conformance rules use."}
*> control: call_prototype_with_its_arguments
*> source-format: free
*>---
*> §2023:14.9.4.4 GR7 (§2014:14.9.4.3 GR7, §2002:14.8.4.3 GR7): "If the NESTED phrase is not specified, program-
*> prototype-name-1 is used to determine the characteristics of the called program." The prototype has one formal
*> parameter, so two arguments do not conform: §2023:14.8.2.1, "The number of arguments in the activating element
*> shall be equal to the number of formal parameters in the activated element". No definition of CPACP is in the
*> compilation group: only the prototype tells. The program that has the statement is not called. Fails if the
*> marked line is accepted in silence.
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
    CALL CPACP USING A B. *> <<
    GOBACK.
END PROGRAM CPACS.
