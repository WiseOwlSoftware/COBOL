*>--- conformance-case
*> id: 2002-GR-13_16_13_3-5
*> rules: [2002-GR-13.16.13.3-5, 2014-GR-13.18.13.3-5, GR-13.18.13.4-5]
*> accept: {from: 2002}
*> requires: [A.3-15, A.3-27, A.4.8]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.13.3 GR5: "If a FORMAT clause is also specified for the file, the logical order of processing for each
*> data item is: — formatting first, then code-set conversion during output operations; — code-set conversion first,
*> then formatting during input operations." §2002:13.16.22.3 GR11: "Data items selected for formatting are restored to
*> the same internal representation when read with the same FORMAT clause on the same implementation". The record is
*> chosen by SELECT WHEN, so its binary item may be formatted: it is written as characters, which the code set then
*> converts, and it comes back as 1238 only if the input undoes the two steps in the other order. A compiler that
*> follows one half of the rule and reverses the other converts the bytes of a binary item, or formats characters it has
*> not yet converted, and gives another number. The test cannot catch a compiler that reverses both halves. Where
*> STANDARD-1 is the machine's own character set, the conversion changes nothing and the order has no effect. GR11 lets
*> the implementor list exceptions to the round trip; one that excludes binary items is outside this test.
*> The later texts have the same rule: §2014:13.18.13.3 GR5, §2023:13.18.13.4 GR5.
IDENTIFICATION DIVISION.
PROGRAM-ID. CSORDER.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET REVD IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "CSORDER.DAT"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  F
    RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS
    FORMAT CHARACTER NUMERIC DATA
    CODE-SET IS REVD.
01  REC-A SELECT WHEN IS-A.
    05 A-KEY PIC X.
       88 IS-A VALUE "A".
    05 A-NUM PIC 9(4) USAGE BINARY.
    05 A-TXT PIC X(4).
01  REC-Z SELECT WHEN OTHER.
    05 Z-KEY PIC X.
    05 Z-TXT PIC X(6).
WORKING-STORAGE SECTION.
01  E-NUM PIC Z(3)9.
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F
    MOVE "A" TO A-KEY
    MOVE 1238 TO A-NUM
    MOVE "0-19" TO A-TXT
    WRITE REC-A
    CLOSE F
    OPEN INPUT F
    READ F
        AT END DISPLAY "NO RECORD"
    END-READ
    MOVE A-NUM TO E-NUM
    DISPLAY A-KEY " " E-NUM " " A-TXT
    CLOSE F
    STOP RUN.
