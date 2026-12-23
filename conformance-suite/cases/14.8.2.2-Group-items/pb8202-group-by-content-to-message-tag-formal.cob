*>--- conformance-case
*> id: pb8202-group-by-content-to-message-tag-formal
*> rules: [SR-14.8.2.2-2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8202. 14.8.2.2 rule 2 (14.8.1.1 in 2014, 14.7.1.1 in 2002): an
*> alphanumeric group passed by content follows "the same" rules "as for a
*> MOVE statement with the argument as the sending operand and the
*> corresponding formal parameter as the receiving operand", and MOVE's
*> syntax rule 1: "The class of identifier-1 or identifier-2 shall not be
*> index, message-tag, object, or pointer".
*> So a group passed by content to a message-tag formal parameter is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8202F.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 GA PIC X(4) VALUE "ABCD".
   05 GB PIC X(4) VALUE "EFGH".
01 IX USAGE INDEX.
PROCEDURE DIVISION.
P1.
    CALL "PB8202FS" AS NESTED USING BY CONTENT G
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8202FS.
DATA DIVISION.
LINKAGE SECTION.
01 F USAGE MESSAGE-TAG.
PROCEDURE DIVISION USING F.
P1.
    DISPLAY "CALLED".
    GOBACK.
END PROGRAM PB8202FS.
END PROGRAM PB8202F.
