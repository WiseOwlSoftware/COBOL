*>--- conformance-case
*> id: free_form_position_seven_is_program_text
*> rules: [2002-SR-6.3-p2, 2014-SR-6.4-p2, GR-6.4.1-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:6.3 and §2014:6.4: "The entire free-form line constitutes the program-text area of the line." There is no
*> indicator area, so an asterisk, a slant or a hyphen in the seventh character position is an operator: 3 * 2 is
*> 6, 8 / 2 is 4 and 9 - 2 is 7. Fails if the asterisk or the slant makes its line a comment line (3 and 8), or the
*> hyphen makes its line a continuation line.
IDENTIFICATION DIVISION.
PROGRAM-ID. FFPOS7.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 99.
01 Y PIC 99.
01 Z PIC 99.
01 N-E PIC Z9.
PROCEDURE DIVISION.
P1.
    COMPUTE X = 3
      * 2
    COMPUTE Y = 8
      / 2
    COMPUTE Z = 9
      - 2
    MOVE X TO N-E
    DISPLAY N-E
    MOVE Y TO N-E
    DISPLAY N-E
    MOVE Z TO N-E
    DISPLAY N-E
    STOP RUN.
