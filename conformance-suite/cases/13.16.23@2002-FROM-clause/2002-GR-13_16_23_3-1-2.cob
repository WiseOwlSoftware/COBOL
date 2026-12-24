*>--- conformance-case
*> id: 2002-GR-13_16_23_3-1-2
*> rules: [2002-GR-13.16.23.3-1, 2002-SR-14.8.1.2-4, 2014-GR-13.18.25.3-1, GR-13.18.25.4-1, 2014-SR-14.9.1.2-4,
*>    SR-14.9.1.3-4]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.23.3 GR1: "The subject of the entry is an output screen item." A refusal: the only item of the screen has
*> a FROM clause, so it is no input item, and the ACCEPT has none. §2002:14.8.1.2 SR4: "Screen-name-1 may reference a
*> group item containing screen items with FROM or VALUE clauses only if the group also contains screen items with TO or
*> USING clauses." A compiler that takes the FROM item as input accepts it.
*> The later texts have the same rule: §2014:13.18.25.3 GR1, §2023:13.18.25.4 GR1, §2014:14.9.1.2 SR4, §2023:14.9.1.3
*> SR4.
IDENTIFICATION DIVISION.
PROGRAM-ID. ACCFROM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-OUT PIC X(3) VALUE SPACES.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC X(3) FROM WS-OUT.
PROCEDURE DIVISION.
MAIN-PARA.
    ACCEPT SCR
    DISPLAY "ACCEPTED"
    STOP RUN.
