*>--- conformance-case
*> id: scr-dump-o-erase-end-of-line-and-end-of-screen
*> rules: [SR-13.18.21.3-1, SR-13.18.21.3-2, GR-13.18.21.1-p1, 2014-SR-13.18.21.2-1, 2014-SR-13.18.21.2-2,
*>     2014-GR-13.18.21-p1, 2002-SR-13.16.19.2-1, 2002-SR-13.16.19.2-2, 2002-GR-13.16.19-p1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-erase-end-of-line-and-end-of-screen.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.18.21.3 SR1: "The word EOL is equivalent to the words END OF LINE." SR2: "The word EOS is equivalent to
*> the words END OF SCREEN." §2023:13.18.21.1: "The ERASE clause clears part of the line or the screen starting at
*> the cursor position", which §2023:13.18.21.4 GR1 names as "the line and column coordinates specified for the
*> subject of the entry". Four lines of ten digits are drawn. ERASE EOL at line 1 column 4 and ERASE END OF LINE at
*> line 2 column 4 leave the two lines alike: three digits, then A, then nothing. ERASE EOS at line 3 column 6
*> leaves five digits and B on line 3 and nothing on line 4. The four lines are drawn again, and ERASE END OF SCREEN
*> at the same place gives lines 3 and 4 the same content as ERASE EOS gave them.
*> A compiler that refuses the words, or clears to the end of the line where it should clear to the end of the
*> screen, or clears from column 1, draws another screen.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXERASW.
DATA DIVISION.
WORKING-STORAGE SECTION.

01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  R1.
    05  LINE 1 COLUMN 1 VALUE "1111111111".
    05  LINE 2 COLUMN 1 VALUE "2222222222".
    05  LINE 3 COLUMN 1 VALUE "3333333333".
    05  LINE 4 COLUMN 1 VALUE "4444444444".
01  R2.
    05  LINE 1 COLUMN 4 ERASE EOL VALUE "A".
01  R3.
    05  LINE 2 COLUMN 4 ERASE END OF LINE VALUE "A".
01  R4.
    05  LINE 3 COLUMN 6 ERASE EOS VALUE "B".
01  R5.
    05  LINE 3 COLUMN 6 ERASE END OF SCREEN VALUE "B".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY R1
    DISPLAY R2
    DISPLAY R3
    DISPLAY R4
    DISPLAY R1
    DISPLAY R5
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
