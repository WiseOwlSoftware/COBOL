*>--- conformance-case
*> id: scr-dump-attributes-of-a-recursive-program
*> rules: [GR-8.6.4-p7, GR-14.6.2.3.2-3, 2014-GR-8.6.3-p7, 2014-GR-14.6.2.1.2.1-3, 2002-GR-8.6.3-p7,
*>     2002-GR-14.5.2.1.2.1-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-attributes-of-a-recursive-program.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.6.4: "screen item attributes in a source element that is not an initial program are treated as static
*> items", and "For static items that are not object data, there is one copy in a run unit." A recursive program
*> has several activations at once, and they have the one copy. The first activation of the called program shows
*> its item with no attribute, as its entry says, turns UNDERLINE on for it and calls the program again; the second
*> activation shows the item underlined, since "The latest settings of the attributes are used when screen-name-1
*> is referenced" (§2023:14.9.39.4 GR11). The count in working storage beside the item is static in the same way
*> and tells the two activations apart.
*> §2023:14.6.2.3.2: static data is placed in the initial state "The first time the program in which it is described
*> is activated after the execution of a CANCEL statement referencing the program", and then "The attributes of
*> screen items are set as specified in the screen description entry." After the CANCEL the first activation shows
*> the item with no attribute again, and the second underlined.
*> A runtime that gives each activation attributes of its own writes no run in the second and fourth dumps; one
*> that keeps the setting through CANCEL writes one in the third.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDATRCT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SDATRCB"
    CANCEL "SDATRCB"
    CALL "SDATRCB"
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
END PROGRAM SDATRCT.

IDENTIFICATION DIVISION.
PROGRAM-ID. SDATRCB IS RECURSIVE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  ACTIVATIONS PIC 9 VALUE 0.
SCREEN SECTION.
01  S1.
    05  SI LINE 1 COLUMN 1 VALUE "AA".
    05  LINE 1 COLUMN 4 PIC 9 FROM ACTIVATIONS.
PROCEDURE DIVISION.
SUB-PARA.
    ADD 1 TO ACTIVATIONS
    DISPLAY S1
    IF ACTIVATIONS = 1
        SET SI ATTRIBUTE UNDERLINE ON
        CALL "SDATRCB"
    END-IF
    GOBACK.
END PROGRAM SDATRCB.
