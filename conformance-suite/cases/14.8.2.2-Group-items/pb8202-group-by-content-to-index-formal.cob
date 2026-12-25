*>--- conformance-case
*> id: pb8202-group-by-content-to-index-formal
*> rules: [SR-14.8.2.2-2, 2014-SR-14.8.1.1-2, 2002-SR-14.7.1.1-2]
*> flag: {kind: syntax, at: {from: 2002}, why: "the descriptions of the argument and the formal parameter are in the text"}
*> control: pb8202_group_and_index_by_content
*> source-format: free
*>---
*> kb/Work PB8202. 14.8.2.2 rule 2 (14.8.1.1 in 2014, 14.7.1.1 in 2002): an
*> alphanumeric group passed by content follows "the same" rules "as for a
*> MOVE statement with the argument as the sending operand and the
*> corresponding formal parameter as the receiving operand", and MOVE's
*> syntax rule 1: "The class of identifier-1 or identifier-2 shall not be
*> index, ...".
*> So the CALL is refused: the formal parameter is an index data item. The
*> control is pb8202_group_and_index_by_content.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8202A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 GA PIC X(4) VALUE "ABCD".
   05 GB PIC X(4) VALUE "EFGH".
01 IX USAGE INDEX.
PROCEDURE DIVISION.
P1.
    CALL "PB8202AS" AS NESTED USING BY CONTENT G *> <<
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8202AS.
DATA DIVISION.
LINKAGE SECTION.
01 F USAGE INDEX.
PROCEDURE DIVISION USING F.
P1.
    DISPLAY "CALLED".
    GOBACK.
END PROGRAM PB8202AS.
END PROGRAM PB8202A.
