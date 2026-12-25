*>--- conformance-case
*> id: set_attribute_each_other_word
*> rules: [2002-FMT-14.8.35.1, 2014-FMT-14.9.35.1, FMT-14.9.39.2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2023:14.9.39.2 (§2014:14.9.35.1, §2002:14.8.35.1), the format for a screen item: SET screen-name ATTRIBUTE
*> with BELL, LOWLIGHT and REVERSE-VIDEO, each ON or OFF. The words BLINK, HIGHLIGHT and UNDERLINE are in
*> 2002-SR-14_8_35_2-15.
*> A compiler that lacks a word does not translate the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. SAEOW.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(5) VALUE "HELLO".
SCREEN SECTION.
01 S1.
   05 F1 LINE 1 COLUMN 1 PIC X(5) FROM W.
PROCEDURE DIVISION.
M-P.
    SET F1 ATTRIBUTE BELL OFF LOWLIGHT ON REVERSE-VIDEO ON
    DISPLAY "ATTRIBUTES SET"
    STOP RUN.
