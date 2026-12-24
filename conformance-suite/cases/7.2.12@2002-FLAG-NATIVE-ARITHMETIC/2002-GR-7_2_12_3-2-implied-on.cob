*>--- conformance-case
*> id: 2002-GR-7_2_12_3-2-implied-on
*> rules: [2002-GR-7.2.12.3-2, 2014-GR-7.3.13.3-2]
*> accept: [2002, 2014]
*> requires: [2002-B.3-4, 2014-A.3-10, 2014-A.4.2]
*> source-format: free
*>---
*> §2002:7.2.12.3 GR2: with standard arithmetic in effect and ON
*> explicitly or implicitly specified, an operation that uses native
*> arithmetic is flagged. The bare directive implies ON, and ADD B TO
*> R, B of usage binary-long (§2002:8.8.1.3), is flagged. The result is
*> unchanged: 07, then 14 after the OFF directive.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6FNA2.
OPTIONS.
    ARITHMETIC IS STANDARD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 B USAGE BINARY-LONG VALUE 7.
01 R PIC 99 VALUE 0.
01 R-E PIC Z9.
PROCEDURE DIVISION.
MAIN-PARA.
>>FLAG-NATIVE-ARITHMETIC
    ADD B TO R
    MOVE R TO R-E
    DISPLAY R-E
>>FLAG-NATIVE-ARITHMETIC OFF
    ADD B TO R
    MOVE R TO R-E
    DISPLAY R-E
    STOP RUN.
