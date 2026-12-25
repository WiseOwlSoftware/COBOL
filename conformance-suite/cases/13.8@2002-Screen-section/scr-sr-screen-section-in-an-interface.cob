*>--- conformance-case
*> id: scr-sr-screen-section-in-an-interface
*> rules: [2002-SR-13.8.2-1, 2014-SR-13.9.2-1, SR-13.9.3-1, 2002-SR-10.5.2-5, 2014-SR-10.6.2-4, SR-10.6.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-screen-section-in-an-interface-control
*> requires: [A.4.2, A.4.10]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.8.2 SR1: "The screen section shall not be specified within an interface definition." A refusal: the screen
*> section stands in the data division of a method prototype of an interface definition. The format of an interface
*> definition has no data division of its own, so a screen section within one is always in a method prototype, and the
*> rule of a prototype refuses it too (§2002:10.5.2 SR5e, §2014:10.6.2 SR4e, §2023:10.6.2 SR4e: "The data division may
*> contain only a linkage section"): no program breaks one of the two alone. Nothing else in the program is wrong. A
*> compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.9.2 SR1, §2023:13.9.3 SR1.
IDENTIFICATION DIVISION.
INTERFACE-ID. SRX002.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. SHOW-IT.
DATA DIVISION.
SCREEN SECTION. *> <<
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
END METHOD SHOW-IT.
END INTERFACE SRX002.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRX002M.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
END PROGRAM SRX002M.
