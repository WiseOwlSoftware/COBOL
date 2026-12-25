*>--- conformance-case
*> id: suite23_high_and_low_value_as_literals
*> rules: [GR-12.3.7.4-10, GR-12.3.7.4-8, 2002-GR-12.2.6.3-8,
*>    2014-GR-12.3.6.3-8, 2002-GR-12.2.6.3-10, 2014-GR-12.3.6.3-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.7.4 GR10: "When specified as literals in the SPECIAL-NAMES paragraph, the figurative constants HIGH-VALUE and
*> LOW-VALUE are associated with those characters having the highest and lowest positions, respectively, in the native
*> national collating sequence, when the NATIONAL phrase is specified, or in the native alphanumeric collating sequence
*> otherwise."
*> In S23HVLN, a program without a PROGRAM COLLATING SEQUENCE clause, HIGH-VALUE and LOW-VALUE are these native characters
*> (§2023:12.3.7.4 GR8, GR9). It gives them to S23HVLR, whose alphabets REV-X and REV-N begin with HIGH-VALUE and end
*> with LOW-VALUE: "HIGH-VALUE THRU LOW-VALUE" is the native sequence turned round. As the program collating
*> sequences they make the native highest character the lowest one, so in S23HVLR an item with it is equal to LOW-VALUE, and
*> an item with the native lowest one is equal to HIGH-VALUE. The class TOP has the literal HIGH-VALUE too: the
*> native highest character is in it, whatever HIGH-VALUE is in the PROCEDURE DIVISION, and the native lowest is not.
*> Fails if a literal of the paragraph follows the program collating sequence, or if the national one takes the
*> alphanumeric character.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23HVLN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 HX PIC X VALUE HIGH-VALUE.
01 LX PIC X VALUE LOW-VALUE.
01 HN PIC N VALUE HIGH-VALUE.
01 LN PIC N VALUE LOW-VALUE.
PROCEDURE DIVISION.
MAIN-P.
    CALL "S23HVLR" USING HX LX HN LN
    STOP RUN.
END PROGRAM S23HVLN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23HVLR.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE IS REV-X REV-N.
SPECIAL-NAMES.
    ALPHABET REV-X IS HIGH-VALUE THRU LOW-VALUE
    ALPHABET REV-N FOR NATIONAL IS HIGH-VALUE THRU LOW-VALUE
    CLASS TOP-X IS HIGH-VALUE
    CLASS TOP-N FOR NATIONAL IS HIGH-VALUE.
DATA DIVISION.
LINKAGE SECTION.
01 HX PIC X.
01 LX PIC X.
01 HN PIC N.
01 LN PIC N.
PROCEDURE DIVISION USING HX LX HN LN.
SUB-P.
    IF HX = LOW-VALUE AND HX NOT = HIGH-VALUE DISPLAY "ALPHANUMERIC HIGHEST IS THE LOWEST"
        ELSE DISPLAY "ALPHANUMERIC HIGHEST IS ELSEWHERE" END-IF
    IF LX = HIGH-VALUE AND LX NOT = LOW-VALUE DISPLAY "ALPHANUMERIC LOWEST IS THE HIGHEST"
        ELSE DISPLAY "ALPHANUMERIC LOWEST IS ELSEWHERE" END-IF
    IF HN = LOW-VALUE AND HN NOT = HIGH-VALUE DISPLAY "NATIONAL HIGHEST IS THE LOWEST"
        ELSE DISPLAY "NATIONAL HIGHEST IS ELSEWHERE" END-IF
    IF LN = HIGH-VALUE AND LN NOT = LOW-VALUE DISPLAY "NATIONAL LOWEST IS THE HIGHEST"
        ELSE DISPLAY "NATIONAL LOWEST IS ELSEWHERE" END-IF
    IF HX IS TOP-X AND LX IS NOT TOP-X DISPLAY "CLASS, ALPHANUMERIC" ELSE DISPLAY "ANOTHER CLASS" END-IF
    IF HN IS TOP-N AND LN IS NOT TOP-N DISPLAY "CLASS, NATIONAL" ELSE DISPLAY "ANOTHER NATIONAL CLASS" END-IF
    GOBACK.
END PROGRAM S23HVLR.
