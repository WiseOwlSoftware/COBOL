*>--- conformance-case
*> id: pb5711-national-group-sign-not-separate-control
*> rules: [SR-13.18.29.3-3, 2014-SR-13.18.29.2-3, 2002-SR-13.16.27.2-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of pb5711-national-group-sign-not-separate:
*> the SIGN clause of N has the SEPARATE phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5711NC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  G GROUP-USAGE NATIONAL SIGN IS TRAILING SEPARATE.
    05  H.
        10  N PIC S9(3) SIGN IS LEADING SEPARATE.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
