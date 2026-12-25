*>--- conformance-case
*> id: mean_and_present_value_of_one_two_and_three
*> rules: [2002-RV-15.48.3-1, 2002-RV-15.61.3-1, 2014-RV-15.56.3-1, 2014-FMT-15.56.1,
*>    2002-FMT-15.48.1]
*> accept: [2002, 2014]
*> source-format: free
*> requires: [arithmetic-standard-2002]
*>---
*> §2002:15.48.3 RV1 and §2002:15.61.3 RV1 give the equivalent arithmetic
*> expression for one, two and n occurrences; under ARITHMETIC IS STANDARD
*> the value equals it (§2002:15.3.1).
*> MEAN: 7; (1 + 2) / 2 = 1.5; (3 + 9 + 6) / 3 = 6. PRESENT-VALUE at rate 1:
*> 8 / 2 = 4; 8 / 2 + 8 / 4 = 6; 8 / 2 + 8 / 4 + 8 / 8 = 7.
*> Fails if the first amount is not discounted, or if every amount is
*> discounted once.
IDENTIFICATION DIVISION.
PROGRAM-ID. MEANPV.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9.99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION MEAN(7)
    DISPLAY "MEAN " E
    COMPUTE E = FUNCTION MEAN(1 2)
    DISPLAY "MEAN " E
    COMPUTE E = FUNCTION MEAN(3 9 6)
    DISPLAY "MEAN " E
    COMPUTE E = FUNCTION PRESENT-VALUE(1 8)
    DISPLAY "PRESENT-VALUE " E
    COMPUTE E = FUNCTION PRESENT-VALUE(1 8 8)
    DISPLAY "PRESENT-VALUE " E
    COMPUTE E = FUNCTION PRESENT-VALUE(1 8 8 8)
    DISPLAY "PRESENT-VALUE " E
    STOP RUN.
