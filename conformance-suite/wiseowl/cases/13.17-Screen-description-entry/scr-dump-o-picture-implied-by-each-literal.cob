*>--- conformance-case
*> id: scr-dump-o-picture-implied-by-each-literal
*> rules: [SR-13.17.3-10, 2014-SR-13.17.2-10, 2002-GR-13.15.3-3]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> output-file: {name: SCREEN.DMP, expected: scr-dump-o-picture-implied-by-each-literal.screen}
*> environment: {WISEOWL_COBOL_SCREEN_DUMP: SCREEN.DMP, WISEOWL_COBOL_TERMINAL_SIZE: 6x30}
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.17.3 SR10: "The PICTURE clause may be omitted when an alphanumeric, boolean, or national literal that is
*> not a zero-length literal is specified in the VALUE clause. A PICTURE clause is implied as follows", "if the
*> literal is alphanumeric, 'PICTURE X(length)'", "if the literal is boolean, 'PICTURE 1(length)'", "if the literal
*> is national, 'PICTURE N(length)'". The usage follows the implied PICTURE (§2023:13.18.60.3 SR13: "if the explicit
*> or implicit picture character-string contains the symbol 'N', a USAGE NATIONAL clause is implied"), so the
*> national literal needs no USAGE clause (§2023:13.18.63.3 SR15). Each of the three lines has an entry with a
*> literal and no PICTURE clause, and after it an entry with neither a LINE nor a COLUMN clause, which starts in the
*> column after the item before it (§2023:13.18.14.4 GR17). The national literal has three characters, of which the
*> second is outside the basic Latin letters, and one character position of a national item is one column (row I11
*> of docs/rearchitecture/DESIGN-screen-facility.md section 2.14): the bar stands at column 4. It stands at column 6
*> after the five alphanumeric characters and at column 5 after the four boolean ones.
*> A compiler that refuses an entry, or gives the national item the length of its encoding, draws no screen or puts
*> a bar elsewhere.
*> The file WISEOWL_COBOL_SCREEN_DUMP names holds the virtual screen after each screen statement
*> (docs/rearchitecture/DESIGN-screen-facility.md section 5.2): a heading with the size and the cursor, the lines,
*> then one line for each run of cells that have attributes or colors. After a DISPLAY screen statement the cursor
*> stands after the last character drawn (the design's row U4; §2023:9.2.4 leaves it undefined).
IDENTIFICATION DIVISION.
PROGRAM-ID. SDXIMPPI.
DATA DIVISION.
WORKING-STORAGE SECTION.

01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE N"NÄT".
    05  VALUE "|".
    05  LINE 2 COLUMN 1 VALUE "ALPHA".
    05  VALUE "|".
    05  LINE 3 COLUMN 1 VALUE B"1011".
    05  VALUE "|".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
    DISPLAY RESULT-GAP
    DISPLAY "SCREEN SHOWN"
    STOP RUN.
