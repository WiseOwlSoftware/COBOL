*>--- conformance-case
*> id: suite23_entries_apply_to_contained_units
*> rules: [GR-12.3.4-1, GR-12.3.6.4-1, 2014-GR-12.3.3-1,
*>    2002-SR-8.4.5-p5, 2014-SR-8.4.5-p5, SR-8.4.6.1-p4,
*>    2002-GR-12.2.5.3-1, 2014-GR-12.3.5.3-1, GR-12.3.7.4-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:12.3.4 GR1: "The entries explicitly or implicitly specified in the configuration section of a source unit that contains
*> other source units apply to each directly or indirectly contained source unit." §2023:12.3.6.4 GR1: "All clauses of the
*> OBJECT-COMPUTER paragraph apply to the source unit in which they are explicitly or implicitly specified and to any
*> source unit contained within that source unit."
*> S23INHA contains S23INHB, which contains S23INHC. Only S23INHA has a configuration section. In each of the three:
*>   OBJECT-COMPUTER: the program collating sequences REV-X and REV-N put B first and give A and C one position after it, so A is
*>   greater than B and equal to C, for alphanumeric and for national operands;
*>   SPECIAL-NAMES: 1,5 is a literal and is edited with a comma, and "X" is in the class MARK;
*>   REPOSITORY: MAX is a function without the word FUNCTION.
*> The separate program S23INHD after them has no section, and none of the entries applies to it: A is not equal to C.
*> Fails if an entry stops at the first or the second level, or if it reaches a unit that is not contained.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23INHA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER.
    PROGRAM COLLATING SEQUENCE FOR ALPHANUMERIC IS REV-X FOR NATIONAL IS REV-N.
SPECIAL-NAMES.
    ALPHABET REV-X FOR ALPHANUMERIC IS "B" "A" ALSO "C"
    ALPHABET REV-N FOR NATIONAL IS N"B" N"A" ALSO N"C"
    CLASS MARK IS "X"
    DECIMAL-POINT IS COMMA.
REPOSITORY.
    FUNCTION MAX INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XA PIC X VALUE "A".
01 NA PIC N VALUE N"A".
01 X PIC X VALUE "X".
01 E PIC 9,9.
PROCEDURE DIVISION.
MAIN-P.
    IF XA > "B" AND XA = "C" DISPLAY "A: ALPHANUMERIC" ELSE DISPLAY "A: NO ALPHANUMERIC" END-IF
    IF NA > N"B" AND NA = N"C" DISPLAY "A: NATIONAL" ELSE DISPLAY "A: NO NATIONAL" END-IF
    IF X IS MARK DISPLAY "A: MARK" ELSE DISPLAY "A: NO MARK" END-IF
    COMPUTE E = MAX (1,5; 0,5)
    DISPLAY "A: " E
    CALL "S23INHB"
    CALL "S23INHD"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23INHB.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XA PIC X VALUE "A".
01 NA PIC N VALUE N"A".
01 X PIC X VALUE "X".
01 E PIC 9,9.
PROCEDURE DIVISION.
SUB-P.
    IF XA > "B" AND XA = "C" DISPLAY "B: ALPHANUMERIC" ELSE DISPLAY "B: NO ALPHANUMERIC" END-IF
    IF NA > N"B" AND NA = N"C" DISPLAY "B: NATIONAL" ELSE DISPLAY "B: NO NATIONAL" END-IF
    IF X IS MARK DISPLAY "B: MARK" ELSE DISPLAY "B: NO MARK" END-IF
    COMPUTE E = MAX (2,5; 0,5)
    DISPLAY "B: " E
    CALL "S23INHC"
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23INHC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XA PIC X VALUE "A".
01 NA PIC N VALUE N"A".
01 X PIC X VALUE "X".
01 E PIC 9,9.
PROCEDURE DIVISION.
SUB-P.
    IF XA > "B" AND XA = "C" DISPLAY "C: ALPHANUMERIC" ELSE DISPLAY "C: NO ALPHANUMERIC" END-IF
    IF NA > N"B" AND NA = N"C" DISPLAY "C: NATIONAL" ELSE DISPLAY "C: NO NATIONAL" END-IF
    IF X IS MARK DISPLAY "C: MARK" ELSE DISPLAY "C: NO MARK" END-IF
    COMPUTE E = MAX (3,5; 0,5)
    DISPLAY "C: " E
    GOBACK.
END PROGRAM S23INHC.
END PROGRAM S23INHB.
END PROGRAM S23INHA.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23INHD.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 XA PIC X VALUE "A".
01 NA PIC N VALUE N"A".
01 MAX PIC 9V9 VALUE 4.5.
01 E PIC 9.9.
PROCEDURE DIVISION.
SUB-P.
    IF XA = "C" DISPLAY "D: ALPHANUMERIC" ELSE DISPLAY "D: NO ALPHANUMERIC" END-IF
    IF NA = N"C" DISPLAY "D: NATIONAL" ELSE DISPLAY "D: NO NATIONAL" END-IF
    MOVE MAX TO E
    DISPLAY "D: " E
    GOBACK.
END PROGRAM S23INHD.
