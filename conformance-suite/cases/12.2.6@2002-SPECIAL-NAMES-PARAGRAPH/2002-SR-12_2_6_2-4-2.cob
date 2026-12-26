*>--- conformance-case
*> id: 2002-SR-12_2_6_2-4-2
*> rules: [2002-SR-12.2.6.2-4, 2014-SR-12.3.6.2-4, SR-12.3.7.3-4]
*> flag: {kind: syntax, at: {from: 2002}, conflict: "the CRT STATUS clause and the description of the item it names,
*>    which has no GLOBAL clause"}
*> control: 2002-SR-12_2_6_2-4-2-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:12.2.6.2 SR4: "In a program definition, data-name-1 and data-name-2 shall be described with the GLOBAL clause
*> if the program definition contains one or more program definitions." A refusal: the program contains another one, and
*> the item of its CRT STATUS clause has no GLOBAL clause. Nothing else in the program is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:12.3.6.2 SR4, §2023:12.3.7.3 SR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. CRTNOGLB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    CRT STATUS IS CRT-ST. *> <<
DATA DIVISION.
WORKING-STORAGE SECTION.
01  CRT-ST PIC X(4). *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. INNERP.
PROCEDURE DIVISION.
MAIN-PARA.
    GOBACK.
END PROGRAM INNERP.
END PROGRAM CRTNOGLB.
