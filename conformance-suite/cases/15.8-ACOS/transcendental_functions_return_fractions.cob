*>--- conformance-case
*> id: transcendental_functions_return_fractions
*> rules: [2014-RV-15.8-p2, 2002-RV-15.7-p2, 2014-RV-15.17-p2,
*>    2002-RV-15.15-p2, 2014-RV-15.82-p2, 2002-RV-15.72-p2, 2002-RV-15.43-p2,
*>    2002-RV-15.60-p2,
*>    RV-15.8.1-p2, RV-15.20.1-p2, RV-15.89.1-p2, RV-15.55.1-p2, RV-15.73.1-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The type of these functions is numeric (§2023:15.8.1, §2023:15.20.1,
*> §2023:15.89.1, §2023:15.55.1, §2023:15.73.1): the value has a
*> fraction, which an integer function cannot return. Each result is the
*> mathematical value rounded to three places: half of pi, the cosine and
*> the tangent of 1, the natural logarithm of 2, and pi.
IDENTIFICATION DIVISION.
PROGRAM-ID. TRFRAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9.999.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E ROUNDED = FUNCTION ACOS(0) DISPLAY "ACOS " E
    COMPUTE E ROUNDED = FUNCTION COS(1) DISPLAY "COS  " E
    COMPUTE E ROUNDED = FUNCTION TAN(1) DISPLAY "TAN  " E
    COMPUTE E ROUNDED = FUNCTION LOG(2) DISPLAY "LOG  " E
    COMPUTE E ROUNDED = FUNCTION PI DISPLAY "PI   " E
    STOP RUN.
