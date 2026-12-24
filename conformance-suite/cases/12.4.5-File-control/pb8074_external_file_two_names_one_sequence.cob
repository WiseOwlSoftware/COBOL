*>--- conformance-case
*> id: pb8074_external_file_two_names_one_sequence
*> rules: [GR-12.4.5.3-1, 2002-GR-12.3.4.3-1, 2014-GR-12.4.4.3-1]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-41]
*> source-format: free
*> portable: unverified
*>---

*> §2023:12.4.5.3 GR1 g), §2002:12.3.4.3 GR1 and §2014:12.4.4.3 GR1: every file control entry of an external file connector has "The same
*> specification of COLLATING SEQUENCE clauses". An alphabet-name is its own source element's word, so AA and BB, both the sequence
*> "Z" THRU "A", are one specification: the second program reads the first one's file, and in its order (Z before A). An
*> implementation that compares the names refuses the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8074NA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET AA IS "Z" THRU "A".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "PB8074N.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
        RECORD KEY IS K COLLATING SEQUENCE IS AA.
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL.
01 R.
   02 K PIC X.
PROCEDURE DIVISION.
    OPEN OUTPUT F
    MOVE "Z" TO K WRITE R
    MOVE "A" TO K WRITE R
    CLOSE F
    CALL "PB8074NB"
    STOP RUN.
END PROGRAM PB8074NA.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8074NB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET BB IS "Z" THRU "A".
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "PB8074N.DAT" ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
        RECORD KEY IS K COLLATING SEQUENCE IS BB.
DATA DIVISION.
FILE SECTION.
FD F IS EXTERNAL.
01 R.
   02 K PIC X.
PROCEDURE DIVISION.
    OPEN INPUT F
    READ F DISPLAY K
    READ F DISPLAY K
    CLOSE F
    GOBACK.
END PROGRAM PB8074NB.
