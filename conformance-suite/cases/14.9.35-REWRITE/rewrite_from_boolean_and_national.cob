*>--- conformance-case
*> id: rewrite_from_boolean_and_national
*> rules: [SR-14.9.35.3-9, SR-14.9.35.3-10, 2014-SR-14.9.33.2-8,
*>    2014-SR-14.9.33.2-9, 2002-SR-14.8.33.2-10, SR-14.9.51.3-11,
*>    2014-SR-14.9.47.2-11]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35, A.4.13]
*> source-format: free
*>---
*> §2023:14.9.35.3 SR9 (§2014:14.9.33.2 SR8): "If identifier-1 references a
*> function and the FILE phrase is not specified, identifier-1 shall reference
*> an alphanumeric, boolean, or national function". SR11 of the WRITE statement
*> (§2023:14.9.51.3) has the same words, but its SR4 leaves the boolean
*> function out, so the WRITE statement here takes the national one and the
*> REWRITE statement shows both.
*> SR10 (§2014:14.9.33.2 SR9, §2002:14.8.33.2 SR10): with the FILE phrase
*> "literal-1 shall be an alphanumeric, boolean, or national literal".
*> B-REC is first 11110000 and then the value 5 in eight boolean characters.
*> N-REC is first abcd, from NATIONAL-OF, and then efgh.
*> L takes a national literal in place of another. K takes a boolean literal
*> in place of one of the same length; the bytes of a boolean literal in a
*> record are the implementor's, so only the I-O status is shown.
*> Fails if one of them is refused, or if a record keeps its first value.
IDENTIFICATION DIVISION.
PROGRAM-ID. RWBOOLN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT B ASSIGN TO "rwbooln-b.dat" FILE STATUS IS FS.
    SELECT N ASSIGN TO "rwbooln-n.dat" FILE STATUS IS FS.
    SELECT L ASSIGN TO "rwbooln-l.dat" FILE STATUS IS FS.
    SELECT K ASSIGN TO "rwbooln-k.dat" FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD B.
01 B-REC PIC 1(8).
FD N.
01 N-REC PIC N(4).
FD L.
01 L-REC PIC N(2).
FD K RECORD IS VARYING IN SIZE FROM 1 TO 80 CHARACTERS.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 W PIC X(80).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT B
    MOVE B"11110000" TO B-REC
    WRITE B-REC
    CLOSE B
    OPEN I-O B
    READ B
    REWRITE B-REC FROM FUNCTION BOOLEAN-OF-INTEGER(5, 8)
    DISPLAY "BOOLEAN FUNCTION " FS
    CLOSE B
    OPEN INPUT B
    READ B
    IF B-REC = B"00000101" DISPLAY "REPLACED" ELSE DISPLAY "WRONG" END-IF
    CLOSE B
    OPEN OUTPUT N
    WRITE N-REC FROM FUNCTION NATIONAL-OF("abcd")
    CLOSE N
    OPEN I-O N
    READ N
    IF N-REC = N"abcd" DISPLAY "WRITTEN" ELSE DISPLAY "WRONG" END-IF
    REWRITE N-REC FROM FUNCTION NATIONAL-OF("efgh")
    DISPLAY "NATIONAL FUNCTION " FS
    CLOSE N
    OPEN INPUT N
    READ N
    IF N-REC = N"efgh" DISPLAY "REPLACED" ELSE DISPLAY "WRONG" END-IF
    CLOSE N
    OPEN OUTPUT L
    WRITE FILE L FROM N"AB"
    CLOSE L
    OPEN I-O L
    READ L
    REWRITE FILE L FROM N"CD"
    DISPLAY "NATIONAL LITERAL " FS
    CLOSE L
    OPEN INPUT L
    READ L
    IF L-REC = N"CD" DISPLAY "REPLACED" ELSE DISPLAY "WRONG" END-IF
    CLOSE L
    OPEN OUTPUT K
    WRITE FILE K FROM B"11110000"
    CLOSE K
    OPEN I-O K
    READ K INTO W
    REWRITE FILE K FROM B"00000101"
    DISPLAY "BOOLEAN LITERAL " FS
    CLOSE K
    STOP RUN.
