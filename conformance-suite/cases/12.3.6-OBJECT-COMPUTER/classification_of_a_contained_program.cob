*>--- conformance-case
*> id: classification_of_a_contained_program
*> rules: [2002-GR-12.2.5.3-6, 2014-GR-12.3.5.3-6, GR-12.3.6.4-6]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:12.3.6.4 GR6 (§2014:12.3.5.3 GR6, §2002:12.2.5.3 GR6): the classifications are those of the computer's coded
*> character set "when the CHARACTER CLASSIFICATION clause is not specified and the source unit is not contained within a
*> source unit for which a CHARACTER CLASSIFICATION clause is specified". CTCIN has no clause and is contained in CTCOUT,
*> which has one, so it takes the classification of the locale (GR1: a clause applies "to any source unit contained within
*> that source unit").
*> Where a locale is in effect ALPHABETIC takes the characters of its category LC_CTYPE, and the space is in no alphabetic
*> class (ISO/IEC 9945, clause 7): "A C" is not ALPHABETIC. With the computer's coded character set it is, since ALPHABETIC
*> allows the space. Each line shows Y or N for the alphanumeric item and then for the national one; "AXC" is alphabetic
*> in both. A compiler that gives every program without the clause the coded character set prints YY in the last line.
IDENTIFICATION DIVISION.
PROGRAM-ID. CTCOUT.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER
    CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT SYSTEM-DEFAULT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC X(3) VALUE "A C".
01 U PIC N(3) USAGE NATIONAL VALUE N"A C".
01 R PIC X(2) VALUE "NN".
PROCEDURE DIVISION.
M1.
    IF T IS ALPHABETIC MOVE "Y" TO R (1:1) END-IF
    IF U IS ALPHABETIC MOVE "Y" TO R (2:1) END-IF
    DISPLAY "OUTER A C " R
    CALL "CTCIN"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. CTCIN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T PIC X(3) VALUE "AXC".
01 U PIC N(3) USAGE NATIONAL VALUE N"AXC".
01 R PIC X(2) VALUE "NN".
PROCEDURE DIVISION.
M1.
    PERFORM CLASSES
    DISPLAY "INNER AXC " R
    MOVE "A C" TO T
    MOVE N"A C" TO U
    MOVE "NN" TO R
    PERFORM CLASSES
    DISPLAY "INNER A C " R
    EXIT PROGRAM.
CLASSES.
    IF T IS ALPHABETIC MOVE "Y" TO R (1:1) END-IF
    IF U IS ALPHABETIC MOVE "Y" TO R (2:1) END-IF.
END PROGRAM CTCIN.
END PROGRAM CTCOUT.
