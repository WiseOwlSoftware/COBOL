*>--- conformance-case
*> id: pb8201_phrase_without_checking
*> rules: [GR-14.7.5-p2, 2014-GR-14.7.4-p2, 2002-GR-14.6.4-p2, DOC-A.1-70, DOC-A.1-179]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8201. WiseOwl COBOL's determination
*> (docs/conformance/3/D-SIZE-ERROR-IN-IDENTIFICATION.md) of what a SIZE
*> ERROR phrase does with a size error of item identification while EC-SIZE
*> is not checked, so that no exception condition is raised (14.6.13.1.1):
*> a function VALUE no intermediate data item holds (1E400) is the
*> statement's size error, taken by the phrase as GnuCOBOL takes it; a zero
*> divisor in an ARGUMENT is not the statement's, and the run unit ends as
*> it does without the phrase (DOC-A.1-70): the last line is ARGUMENT, and
*> neither phrase runs.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8201PO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(4) VALUE 5.
01 Z PIC 9(4) VALUE 0.
01 A PIC 9(4) VALUE 7.
01 SA PIC X(4).
01 F FLOAT-LONG VALUE 3.
PROCEDURE DIVISION.
MP.
    DISPLAY "VALUE ALONE"
    COMPUTE A = FUNCTION EXP10(400)
      ON SIZE ERROR DISPLAY "  ON"
      NOT ON SIZE ERROR DISPLAY "  NOT"
    END-COMPUTE
    MOVE A TO SA DISPLAY "  A=" SA
    DISPLAY "VALUE BESIDE AN OPERATOR"
    COMPUTE F = 1 + FUNCTION EXP10(400)
      ON SIZE ERROR DISPLAY "  ON"
      NOT ON SIZE ERROR DISPLAY "  NOT"
    END-COMPUTE
    MOVE A TO SA DISPLAY "  A=" SA
    DISPLAY "VALUE IN ADD"
    ADD FUNCTION EXP10(400) TO A
      ON SIZE ERROR DISPLAY "  ON"
      NOT ON SIZE ERROR DISPLAY "  NOT"
    END-ADD
    MOVE A TO SA DISPLAY "  A=" SA
    DISPLAY "NOT PHRASE ALONE"
    ADD FUNCTION EXP10(400) TO A
      NOT ON SIZE ERROR DISPLAY "  NOT"
    END-ADD
    MOVE A TO SA DISPLAY "  A=" SA
    DISPLAY "ARGUMENT"
    ADD FUNCTION SQRT(N / Z) TO A
      ON SIZE ERROR DISPLAY "  ON"
      NOT ON SIZE ERROR DISPLAY "  NOT"
    END-ADD
    MOVE A TO SA DISPLAY "  A=" SA
    STOP RUN.
