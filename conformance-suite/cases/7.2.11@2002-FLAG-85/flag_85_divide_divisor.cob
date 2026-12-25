*>--- conformance-case
*> id: flag_85_divide_divisor
*> rules: [2002-GR-7.2.11.3-4, 2014-GR-7.3.12.3-4]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_divide_divisor_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR4 d: "In a DIVIDE statement with the REMAINDER
*> phrase, if the quotient data item is not described with a sign (there
*> is no S in the PICTURE clause) and either the divisor or dividend is
*> described with a sign, the DIVIDE statement shall be flagged." The
*> divisor has a sign.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85DV.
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
    DIVIDE DB INTO DA GIVING DQ REMAINDER DR *> <<
    MOVE DR TO R-E
    DISPLAY "REMAINDER" R-E
    STOP RUN.
