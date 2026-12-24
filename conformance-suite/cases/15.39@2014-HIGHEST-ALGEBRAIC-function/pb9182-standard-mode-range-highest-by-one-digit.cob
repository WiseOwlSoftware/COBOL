*>--- conformance-case
*> id: pb9182-standard-mode-range-highest-by-one-digit
*> rules: [2014-RV-15.39.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2014:15.39.3 RV1, §2014:15.54.3 RV1 (§2014:8.8.4.1.3.3 GR3l): under ARITHMETIC IS STANDARD the extreme value of the
*> entry shall lie within the standard intermediate data item, which reaches 10^1000 - 10^968 (§2014:8.8.1.3.1.1).
*> 33 nines at E+999 are 10^1000 - 10^967, beyond it, so the reference is refused; measured against
*> standard-decimal's 9.99E+6144 it would compile.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9182D.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 F PIC 9.9(32)E+999.
PROCEDURE DIVISION.
MAIN.
    DISPLAY FUNCTION HIGHEST-ALGEBRAIC(F)
    STOP RUN.
