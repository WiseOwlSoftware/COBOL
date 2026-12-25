*>--- conformance-case
*> id: letterless_procedure_names_and_repeated_level_numbers
*> rules: [SR-8.3.2.2-p5, 2014-SR-8.3.1.1.1-p5, 2002-SR-8.3.1.1.1-p5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:8.3.2.2 p5, §2014:8.3.1.1.1 p5, §2002:8.3.1.1.1 p5: "With the exception of section-names, paragraph-names, and level-numbers,
*> each user-defined word shall contain at least one basic letter or extended letter. Level-numbers need not be unique; a given
*> specification of a level-number may be identical to any other level-number."
*>  EXEMPT  the section-names 10 and 20 and the paragraph-names 1 and 2-0 have no letter. Section 20 is performed, then its paragraph
*>          2-0 alone.
*>  LEVEL   the level-numbers 01, 02 and 77 stand twice or more, 02 in two groups, and 01 is a paragraph-name too.
*> Fails if a word without a letter is refused there, or if a level-number is taken for a word that may be defined once only.
IDENTIFICATION DIVISION.
PROGRAM-ID. S24LPN.
DATA DIVISION.
WORKING-STORAGE SECTION.
77 A PIC X VALUE "A".
77 B PIC X VALUE "B".
01 G1.
    02 C PIC X VALUE "C".
    02 D PIC X VALUE "D".
01 G2.
    02 E PIC X VALUE "E".
    02 F PIC X VALUE "F".
PROCEDURE DIVISION.
10 SECTION.
1.
    DISPLAY A B G1 G2
    PERFORM 20
    PERFORM 2-0
    GO TO 01.
20 SECTION.
2.
    DISPLAY "PARAGRAPH 2".
2-0.
    DISPLAY "PARAGRAPH 2-0".
30 SECTION.
01.
    DISPLAY "PARAGRAPH 01"
    STOP RUN.
