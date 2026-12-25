*>--- conformance-case
*> id: SR-12_3_3-2
*> rules: [SR-12.3.3-2, FMT-12.3.5.2, FMT-10.6.1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:12.3.3 SR2: "The configuration section shall not be specified in a method definition."
*> The section is specified in the class definition, and its entries apply to the methods that the class contains
*> (§2023:12.3.4 GR1): with DECIMAL-POINT IS COMMA the method, which has an environment division without the section, edits
*> 2,5 with a comma. The refused side is shown by the flag test g2-configuration-section-in-method.
*> Fails if the section is refused in the class definition, or if the method does not get its entries.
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
