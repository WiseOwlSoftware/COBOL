*>--- conformance-case
*> id: pb9182-standard-mode-range-lowest
*> rules: [2014-RV-15.54.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2014:15.39.3 RV1, §2014:15.54.3 RV1 (§2014:8.8.4.1.3.3 GR3l): under ARITHMETIC IS STANDARD the extreme value of the
*> entry shall lie within the standard intermediate data item, which reaches 10^1000 - 10^968 (§2014:8.8.1.3.1.1).
*> -99999.9E+999 is -9.99999E+1003, beyond it, so the reference is refused; measured against
*> standard-decimal's 9.99E+6144 it would compile.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9182C.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC +9(5).9E+999.
PROCEDURE DIVISION.
MAIN.
    DISPLAY FUNCTION LOWEST-ALGEBRAIC(F)
    STOP RUN.
