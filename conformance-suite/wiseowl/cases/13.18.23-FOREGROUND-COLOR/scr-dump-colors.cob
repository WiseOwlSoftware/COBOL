*>--- conformance-case
*> id: scr-dump-colors
*> rules: [GR-13.18.23.4-2, GR-13.18.23.4-3, GR-13.18.23.4-4, GR-13.18.4.4-2, GR-13.18.4.4-3, GR-13.17.4-1,
*>    2014-GR-13.18.23.3-2, 2014-GR-13.18.23.3-3, 2014-GR-13.18.23.3-4, 2014-GR-13.18.4.3-2, 2014-GR-13.18.4.3-3,
*>    2014-GR-13.17.3-1, 2002-GR-13.16.21.3-3, 2002-GR-13.16.21.3-4, 2002-GR-13.16.4.3-3, 2002-GR-13.15.3-1,
*>    2002-GR-13.16.21.3-2, 2002-GR-13.16.4.3-2, GR-9.2.7-p1, 2014-GR-9.2.7-p1, 2002-GR-9.2.7-p1, DOC-A.1-11,
*>    DOC-A.1-83, 2014-DOC-A.1-11, 2014-DOC-A.1-76, 2002-DOC-B.1-11, 2002-DOC-B.1-63]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-colors.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.23.4 GR2 and §2023:13.18.4.4 GR2: "Integer-1 or the content of the data item referenced by
*> identifier-1 specifies the color number". AB has foreground 4 and background 1; CD takes foreground 3 from WS-C
*> and KL background 6 from WS-K. GR3 of each: a clause at the group level applies to each elementary item of the
*> group, so EF has foreground 7 and background 2; GH writes BACKGROUND-COLOR 5 itself and §2023:13.17.4 GR1 gives
*> it that one ("the clause that appears at the lowest level of the hierarchy is the one that takes effect"), with
*> the group's foreground. §2023:13.18.23.4 GR4: for a value not in the range 0 to 7 "the foreground color is
*> implementor-defined"; WiseOwl COBOL's determination (row I5 of docs/rearchitecture/DESIGN-screen-facility.md
*> section 2.14) is the screen's default color, so IJ, whose color item holds 9, has no color of its own.
*> A compiler that swaps the two colors, ignores an identifier, or gives IJ a color writes other runs.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDCOLOR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-C PIC 9 VALUE 3.
01  WS-K PIC 9 VALUE 6.
01  WS-BAD PIC 9 VALUE 9.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 FOREGROUND-COLOR 4 BACKGROUND-COLOR 1 VALUE "AB".
    05  LINE 1 COLUMN 4 FOREGROUND-COLOR WS-C VALUE "CD".
    05  LINE 1 COLUMN 7 BACKGROUND-COLOR WS-K VALUE "KL".
    05  G1 BACKGROUND-COLOR 2 FOREGROUND-COLOR 7.
        10  LINE 2 COLUMN 1 VALUE "EF".
        10  LINE 2 COLUMN 4 BACKGROUND-COLOR 5 VALUE "GH".
    05  LINE 3 COLUMN 1 FOREGROUND-COLOR WS-BAD VALUE "IJ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
