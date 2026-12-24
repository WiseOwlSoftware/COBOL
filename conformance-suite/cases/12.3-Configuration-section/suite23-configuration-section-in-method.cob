*>--- conformance-case
*> id: suite23-configuration-section-in-method
*> rules: [SR-12.3.3-2]
*> flag: {kind: syntax, at: {from: 2023}, why: "Syntax rule 2 of the configuration section"}
*> control: SR-12_3_3-2
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.3.3 SR2: "The configuration section shall not be specified in a method definition."
*> The method of the control has the section header in its environment division. No paragraph follows it, and each
*> paragraph is optional (§2023:12.3.2), so the section itself is the only fault.
IDENTIFICATION DIVISION.
CLASS-ID. GREETER.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. SAYHI.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION. *> <<
DATA DIVISION.
LOCAL-STORAGE SECTION.
01 V PIC 9V9 VALUE 2,5.
01 V-E PIC 9,9.
PROCEDURE DIVISION.
    MOVE V TO V-E
    DISPLAY "HI FROM METHOD " V-E.
END METHOD SAYHI.
END FACTORY.
END CLASS GREETER.
IDENTIFICATION DIVISION.
PROGRAM-ID. MAINPROG.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS GREETER.
PROCEDURE DIVISION.
    INVOKE GREETER "SAYHI"
    DISPLAY "DONE"
    STOP RUN.
END PROGRAM MAINPROG.
