*>--- conformance-case
*> id: flag_85_divide_divisor_control
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> The control of flag_85_divide_divisor: the same program with a
*> quotient that has a sign, and the directive is the same.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85DVC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 DA PIC 99.
01 DB PIC S99.
01 DQ PIC 99.
01 DS PIC S99.
01 DR PIC 99.
01 Q-E PIC ZZ9.
01 R-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 17 TO DA
    MOVE 5 TO DB
    MOVE 9 TO DQ DS
>>FLAG-85 ALL
    DIVIDE DB INTO DA GIVING DS REMAINDER DR *> <<
    MOVE DR TO R-E
    DISPLAY "REMAINDER" R-E
    STOP RUN.
