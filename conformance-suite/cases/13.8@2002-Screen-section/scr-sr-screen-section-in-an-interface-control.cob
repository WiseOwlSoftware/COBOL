*>--- conformance-case
*> id: scr-sr-screen-section-in-an-interface-control
*> rules: [2002-SR-13.8.2-1, 2014-SR-13.9.2-1, SR-13.9.3-1, 2002-SR-10.5.2-5, 2014-SR-10.6.2-4, SR-10.6.2-4]
*> accept: {from: 2002}
*> requires: [A.4.2, A.4.10]
*> source-format: free
*> portable: unverified
*>---
*> The control of scr-sr-screen-section-in-an-interface: the same program with the method prototype of the interface
*> without its data division, and so without the screen section. The program after the interface (SRX002M there,
*> SRC002M here) is what the run of the control executes.
IDENTIFICATION DIVISION.
INTERFACE-ID. SRC002.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. SHOW-IT.
PROCEDURE DIVISION.
END METHOD SHOW-IT.
END INTERFACE SRC002.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRC002M.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
END PROGRAM SRC002M.
