*>--- conformance-case
*> id: scr-sr-screen-section-in-an-interface
*> rules: [2002-SR-13.8.2-1, 2014-SR-13.9.2-1, SR-13.9.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.8.2 SR1: "The screen section shall not be specified within an interface definition." A refusal: the screen
*> section stands in the data division of a method prototype of an interface definition. Nothing else in the program
*> is wrong. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.9.2 SR1, §2023:13.9.3 SR1.
IDENTIFICATION DIVISION.
INTERFACE-ID. SRX002.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. SHOW-IT.
DATA DIVISION.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 VALUE "A".
PROCEDURE DIVISION.
END METHOD SHOW-IT.
END INTERFACE SRX002.
