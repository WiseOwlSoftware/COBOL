*>--- conformance-case
*> id: scr-sr-screen-section-in-a-method
*> rules: [2002-SR-13.8.2-1, 2014-SR-13.9.2-1, SR-13.9.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-screen-section-in-a-method-control
*> requires: [A.4.2, A.4.10]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.8.2 SR1: "Within a class definition, the screen section may be specified only in a factory definition or
*> an instance definition, but not in a method definition." A refusal: the screen section stands in the data division
*> of a method of the instance definition. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.9.2 SR1, §2023:13.9.3 SR1.
IDENTIFICATION DIVISION.
CLASS-ID. SRX001 INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. SHOW-IT.
DATA DIVISION.
SCREEN SECTION. *> <<
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
    CONTINUE.
END METHOD SHOW-IT.
END OBJECT.
END CLASS SRX001.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX001M.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
END PROGRAM SRX001M.
