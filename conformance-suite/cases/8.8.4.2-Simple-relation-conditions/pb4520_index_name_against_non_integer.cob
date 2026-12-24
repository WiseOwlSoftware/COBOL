*>--- conformance-case
*> id: pb4520_index_name_against_non_integer
*> rules: [GR-8.8.4.2.13-2, 2014-GR-8.8.4.1.1.10-2]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4520, PB4613. Fails on the fault that record is of: comparing an index-name with a non-integer numeric item or
*> literal gives the wrong result.
*> §2023:8.8.4.2.13 rule 2): relation tests may be made between "an index-name and a numeric data item or numeric literal.
*> The occurrence number that corresponds to the value of the index-name is compared to the data item or literal." The
*> occurrence number is 2 after `SET WS-I TO 2`, so 2 < 2.5, 2 < 2.5, 1.5 < 2 and 2 = 2.0 are true and 2 > 2.0 is false:
*> The source is legal: WS-N is a numeric data item and 2.5, 1.5 and 2.0 are numeric literals, which rule 2) admits without
*> an integer restriction.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4520FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-TAB.
   05 WS-E PIC X OCCURS 5 INDEXED BY WS-I.
01 WS-N PIC S9V9 VALUE 2.5.
PROCEDURE DIVISION.
MAIN-PARA.
    SET WS-I TO 2
    IF WS-I < WS-N DISPLAY "T1 LT" ELSE DISPLAY "T1 NOT LT" END-IF
    IF WS-I < 2.5 DISPLAY "T2 LT" ELSE DISPLAY "T2 NOT LT" END-IF
    IF 1.5 < WS-I DISPLAY "T3 LT" ELSE DISPLAY "T3 NOT LT" END-IF
    IF WS-I = 2.0 DISPLAY "T4 EQ" ELSE DISPLAY "T4 NOT EQ" END-IF
    IF WS-I > 2.0 DISPLAY "T5 GT" ELSE DISPLAY "T5 NOT GT" END-IF
    STOP RUN.
