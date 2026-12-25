*>--- conformance-case
*> id: present_value_of_one_two_and_three_amounts
*> rules: [RV-15.74.4-1, RV-15.74.1-p2, 2014-RV-15.69.3-1,
*>    2014-RV-15.69-p2, 2002-RV-15.61.3-1, 2002-RV-15.61-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> PRESENT-VALUE divides the i-th amount by the i-th power of one plus
*> the rate (§2023:15.74.4 RV1). The rate 1 gives 5 / 2; 4 / 2 + 6 / 4; 8
*> / 2 + 8 / 4 + 8 / 8. With the first power for each amount the last two
*> are 5.00 and 12.00. The type of the function is numeric
*> (§2023:15.74.1): an integer function would return no fraction, so not
*> 2.50.
IDENTIFICATION DIVISION.
PROGRAM-ID. PVAMTS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 99.99.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E ROUNDED = FUNCTION PRESENT-VALUE(1 5) DISPLAY E
    COMPUTE E ROUNDED = FUNCTION PRESENT-VALUE(1 4 6) DISPLAY E
    COMPUTE E ROUNDED = FUNCTION PRESENT-VALUE(1 8 8 8) DISPLAY E
    STOP RUN.
