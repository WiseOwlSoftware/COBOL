*>--- conformance-case
*> id: scr-dump-attributes-of-a-function
*> rules: [GR-8.6.4-p6, GR-14.6.2.3.2-1, 2014-GR-8.6.3-p6, 2014-GR-14.6.2.1.2.1-1, 2002-GR-8.6.3-p6,
*>     2002-GR-14.5.2.1.2.1-1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-attributes-of-a-function.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 3x10}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.6.4: "screen item attributes in a source element that is not an initial program are treated as static
*> items. These items are set to their initial state each time the runtime element or object containing them is
*> set to its initial state", and §2023:14.6.2.3.2 places static data in the initial state "The first time the
*> function, method, or program in which it is described is activated in a run unit." A function is such a source
*> element: its screen item attributes are in the initial state at its first activation and in the last-used state
*> at each later one. The function shows its item and then turns UNDERLINE on for it. The first reference shows
*> the item with no attribute, as its entry says; the second shows it underlined, since "The latest settings of the
*> attributes are used when screen-name-1 is referenced" (§2023:14.9.39.4 GR11). The count in the function's
*> working storage is static in the same way and tells the two activations apart.
*> A runtime that gives each activation of a function attributes of its own writes no run in the second dump.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
FUNCTION-ID. SDATFNF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  ACTIVATIONS PIC 9 VALUE 0.
LINKAGE SECTION.
01  RESULT PIC 9.
SCREEN SECTION.
01  S1.
    05  SI LINE 1 COLUMN 1 VALUE "AA".
    05  LINE 1 COLUMN 4 PIC 9 FROM ACTIVATIONS.
PROCEDURE DIVISION RETURNING RESULT.
SUB-PARA.
    ADD 1 TO ACTIVATIONS
    DISPLAY S1
    SET SI ATTRIBUTE UNDERLINE ON
    MOVE ACTIVATIONS TO RESULT
    GOBACK.
END FUNCTION SDATFNF.

IDENTIFICATION DIVISION.
PROGRAM-ID. SDATFNT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION SDATFNF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  SEEN PIC 9.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
PROCEDURE DIVISION.
MAIN-PARA.
    COMPUTE SEEN = SDATFNF
    COMPUTE SEEN = SDATFNF
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
END PROGRAM SDATFNT.
