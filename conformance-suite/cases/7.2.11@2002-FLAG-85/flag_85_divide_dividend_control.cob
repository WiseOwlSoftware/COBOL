*>--- conformance-case
*> id: flag_85_divide_dividend_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_divide_dividend: neither the divisor nor the
*> dividend has a sign, and all the options are on. The marked line
*> draws no flag.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85DDC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DA PIC 99.
01 DB PIC 99.
01 DQ PIC 99.
01 DR PIC 99.
01 Q-E PIC ZZ9.
01 R-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 17 TO DA
    MOVE 5 TO DB
>>FLAG-85 ALL ON
    DIVIDE DA BY DB GIVING DQ REMAINDER DR *> <<
    MOVE DQ TO Q-E
    MOVE DR TO R-E
    DISPLAY "QUOTIENT" Q-E " REMAINDER" R-E
    STOP RUN.
