*>--- conformance-case
*> id: 2002-GR-14_8_1_3-1
*> rules: [2002-GR-14.8.1.3-1, 2002-GR-14.8.1.3-3, 2014-GR-14.9.1.3-1, GR-14.9.1.4-1, 2014-GR-14.9.1.3-3,
*>    GR-14.9.1.4-3]
*> accept: {from: 2002}
*> source-format: free
*> stdin: 2002-GR-14_8_1_3-1.txt
*> portable: unverified
*>---
*> §2002:14.8.1.3 GR1: "The ACCEPT statement causes the transfer of data from the hardware device. This data replaces
*> the content of the data item referenced by identifier-1". §2002:14.8.1.3 GR3: "If a hardware device is capable of
*> transferring data of the same size as the receiving data item, the transferred data is stored in the receiving data
*> item." The conversion between the device and the item is the implementor's, so the characters are not displayed. The
*> input is one line of five characters, the item has five, and the program compares the item with the value it had
*> before.
*> A compiler that leaves the item as it was displays NOT REPLACED. One that stores beyond the item changes SENTINEL.
*> The later texts have the same rule: §2014:14.9.1.3 GR1, §2023:14.9.1.4 GR1, §2014:14.9.1.3 GR3, §2023:14.9.1.4 GR3.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCREP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 GRP.
   05 IN-ITEM PIC X(5) VALUE "ZZZZZ".
   05 SENTINEL PIC X(5) VALUE "YYYYY".
PROCEDURE DIVISION.
MAIN-P.
    ACCEPT IN-ITEM
    IF IN-ITEM = "ZZZZZ"
        DISPLAY "NOT REPLACED"
    ELSE
        DISPLAY "REPLACED"
    END-IF
    DISPLAY "SENTINEL=" SENTINEL
    STOP RUN.
