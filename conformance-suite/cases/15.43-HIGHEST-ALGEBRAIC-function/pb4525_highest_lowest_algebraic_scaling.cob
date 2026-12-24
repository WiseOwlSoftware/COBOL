*>--- conformance-case
*> id: pb4525_highest_lowest_algebraic_scaling
*> rules: [RV-15.43.4-2, RV-15.58.4-2, GR-13.18.40.4-14, 2014-RV-15.39.3-2, 2014-RV-15.54.3-2, 2014-GR-13.18.40.3-13]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4525, PB4613. Fails on the fault that record is of: HIGHEST-ALGEBRAIC / LOWEST-ALGEBRAIC count trailing P
*> scaling positions twice (PIC 999PP gives 9999900).
*> §2023:15.43.4 rule 2 (2014, 2023; the function is new in 2014): "The value returned is equal to the positive algebraic
*> value of greatest finite magnitude that may be represented in argument-1." §2023:15.58.4 rule 2: "The value returned is
*> equal to the lowest finite algebraic value that may be represented in argument-1." §2023:13.18.40.4 rule 14: "each symbol
*> 'P' is counted in the maximum number of digit positions" and the algebraic value "assumes the decimal point in the
*> prescribed position and zero in place of each digit position specified by the symbol 'P'". So `999PP` holds at most 99900
*> and `S99PP` at least -9900.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4525FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-A PIC 999PP VALUE 0.
01 WS-B PIC S99PP VALUE 0.
01 WS-C PIC PP99 VALUE 0.
01 WS-R PIC S9(9)V9(6) VALUE 0.
PROCEDURE DIVISION.
    COMPUTE WS-R = FUNCTION HIGHEST-ALGEBRAIC (WS-A)
    DISPLAY "HA 999PP  " WS-R
    COMPUTE WS-R = FUNCTION LOWEST-ALGEBRAIC (WS-B)
    DISPLAY "LA S99PP  " WS-R
    COMPUTE WS-R = FUNCTION HIGHEST-ALGEBRAIC (WS-C)
    DISPLAY "HA PP99   " WS-R
    MOVE 99999 TO WS-A
    COMPUTE WS-R = WS-A
    DISPLAY "MOVE MAX  " WS-R
    STOP RUN.
