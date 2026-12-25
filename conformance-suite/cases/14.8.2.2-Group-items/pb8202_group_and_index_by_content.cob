*>--- conformance-case
*> id: pb8202_group_and_index_by_content
*> rules: [SR-14.8.2.2-2, 2014-SR-14.8.1.1-2, 2002-SR-14.7.1.1-2,
*>    GR-14.8.2.3.3-L2.2, 2014-SR-14.8.1.2.2-L2.2,
*>    2002-SR-14.7.1.2.2-L2.2, 2002-SR-13.16.58.2-9,
*>    SR-13.18.60.3-10, 2002-SR-14.7.1-p2, 2014-SR-14.8.1-p2, SR-14.8.2.1-p2]
*> accept: {from: 2002}
*> source-format: free
*>---
*> kb/Work PB8202. 14.8.2.2 rule 2 (14.8.1.1 in 2014, 14.7.1.1 in 2002): an
*> alphanumeric group passed by content follows "the same" rules "as for a
*> MOVE statement with the argument as the sending operand and the
*> corresponding formal parameter as the receiving operand", and MOVE's
*> syntax rule 1: "The class of identifier-1 or identifier-2 shall not be
*> index, ...".
*> The controls of pb8202-group-by-content-to-index-formal: a MOVE of the
*> group to an alphanumeric item is valid, so F is ABCDEFGH; an index data
*> item passed to an index data item follows a SET statement (14.8.2.3.3
*> rule 2b), so the formal compares equal to the occurrence it was set from.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8202E.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 GA PIC X(4) VALUE "ABCD".
   05 GB PIC X(4) VALUE "EFGH".
01 IX USAGE INDEX.
01 T.
   05 E PIC X OCCURS 5 INDEXED BY TI.
PROCEDURE DIVISION.
P1.
    CALL "PB8202ES" AS NESTED USING BY CONTENT G
    SET TI TO 3
    SET IX TO TI
    CALL "PB8202EI" AS NESTED USING BY CONTENT IX
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8202ES.
DATA DIVISION.
LINKAGE SECTION.
01 F PIC X(8).
PROCEDURE DIVISION USING F.
P1.
    DISPLAY "F=" F
    GOBACK.
END PROGRAM PB8202ES.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8202EI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X OCCURS 5 INDEXED BY TI.
LINKAGE SECTION.
01 F USAGE INDEX.
PROCEDURE DIVISION USING F.
P1.
    SET TI TO F
    IF TI = 3 DISPLAY "INDEX=3" ELSE DISPLAY "INDEX WRONG" END-IF
    GOBACK.
END PROGRAM PB8202EI.
END PROGRAM PB8202E.
