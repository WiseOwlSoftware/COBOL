*>--- conformance-case
*> id: 2002-GR-13_15_3-2
*> rules: [2002-GR-13.15.3-2, 2014-GR-13.17.3-2, GR-13.17.4-2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.15.3 GR2: "If the HIGHLIGHT and LOWLIGHT clauses are both specified in the hierarchy of a screen item, the
*> clause that appears at the lowest level of the hierarchy is the one that takes effect." An item with LOWLIGHT stands
*> in a group with HIGHLIGHT, and the other way round. Both are legal by this rule, and each DISPLAY is successful. A
*> compiler that applies the clause of the group to its items before it looks for a conflict refuses the program. Which
*> intensity the item has is seen on the terminal only.
*> The later texts have the same rule: §2014:13.17.3 GR2, §2023:13.17.4 GR2.
>>TURN EC-SCREEN CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. HILOW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-A PIC X(3) VALUE SPACES.
01  RESULTS.
    05  R1 PIC X(4) VALUE "NONE".
    05  R2 PIC X(4) VALUE "NONE".
SCREEN SECTION.
01  S1 HIGHLIGHT.
    05  LINE 1 COLUMN 1 VALUE " " LOWLIGHT.
01  S2 LOWLIGHT.
    05  LINE 1 COLUMN 1 VALUE " " HIGHLIGHT.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        ON EXCEPTION MOVE "EXC" TO R1
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY S2
        ON EXCEPTION MOVE "EXC" TO R2
        NOT ON EXCEPTION MOVE "OK" TO R2
    END-DISPLAY
    DISPLAY "LOWLIGHT UNDER HIGHLIGHT " R1
    DISPLAY "HIGHLIGHT UNDER LOWLIGHT " R2
    STOP RUN.
