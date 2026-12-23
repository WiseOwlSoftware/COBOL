*>--- conformance-case
*> id: pb8202-group-by-content-to-index-formal-of-a-method
*> rules: [SR-14.8.2.2-2, 2014-SR-14.8.1.1-2, 2002-SR-14.7.1.1-2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8202. 14.8.2.2 rule 2 (14.8.1.1 in 2014, 14.7.1.1 in 2002): an
*> alphanumeric group passed by content follows "the same" rules "as for a
*> MOVE statement with the argument as the sending operand and the
*> corresponding formal parameter as the receiving operand", and MOVE's
*> syntax rule 1: "The class of identifier-1 or identifier-2 shall not be
*> index, ...".
*> The same argument of an INVOKE, whose method has an index data item as its
*> formal parameter, is refused.
IDENTIFICATION DIVISION.
CLASS-ID. PB8202C INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS BASE.
IDENTIFICATION DIVISION.
OBJECT.
PROCEDURE DIVISION.
METHOD-ID. PB8202M.
DATA DIVISION.
LINKAGE SECTION.
01 F USAGE INDEX.
PROCEDURE DIVISION USING F.
P1.
    DISPLAY "CALLED".
END METHOD PB8202M.
END OBJECT.
END CLASS PB8202C.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8202D.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. CLASS PB8202C.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 GA PIC X(4) VALUE "ABCD".
   05 GB PIC X(4) VALUE "EFGH".
01 IX USAGE INDEX.
01 O USAGE OBJECT REFERENCE PB8202C.
PROCEDURE DIVISION.
P1.
    INVOKE PB8202C "NEW" RETURNING O
    INVOKE O "PB8202M" USING BY CONTENT G
    STOP RUN.
END PROGRAM PB8202D.
