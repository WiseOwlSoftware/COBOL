*>--- conformance-case
*> id: rewrite_file_from_function
*> rules: [SR-14.9.35.3-8, 2014-SR-14.9.33.2-7, 2002-SR-14.8.33.2-8,
*>    2002-GR-14.8.33.3-8]
*> accept: {from: 2002}
*> requires: [A.3-32, A.3-35, A.4.13]
*> source-format: free
*>---
*> §2014:14.9.33.2 SR7: "If identifier-1 references a function and the FILE phrase is specified, identifier-1 shall reference
*> an alphanumeric or national function." So REWRITE FILE takes each of the two:
*>   REVERSE is an alphanumeric function: it returns 4 characters, the length of the record it replaces, so the REWRITE
*>   is successful and the record holds DCBA (§2014:14.9.33.3 GR8a: the record "having the same class, category, usage, and
*>   length as the returned value of the intrinsic function").
*>   NATIONAL-OF is a national function: it returns 4 national characters, the length of a PIC N(4) record.
*> A national item is compared inside the program: its display form is the implementor's. The refused side, a function of
*> another class, is pb7263's.
IDENTIFICATION DIVISION.
PROGRAM-ID. RWFUNC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "rwfunca.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
    SELECT G ASSIGN TO "rwfuncn.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(4).
FD G.
01 N PIC N(4) USAGE NATIONAL.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 W PIC X(4) VALUE "ABCD".
01 V PIC X(4) VALUE "WXYZ".
PROCEDURE DIVISION.
M1.
    OPEN OUTPUT F
    MOVE "0000" TO R
    WRITE R
    CLOSE F
    OPEN I-O F
    READ F
    REWRITE FILE F FROM FUNCTION REVERSE (W)
    DISPLAY "REWRITE " FS
    CLOSE F
    OPEN INPUT F
    READ F
    DISPLAY "READ " FS " " R
    CLOSE F
    OPEN OUTPUT G
    MOVE N"0000" TO N
    WRITE N
    CLOSE G
    OPEN I-O G
    READ G
    REWRITE FILE G FROM FUNCTION NATIONAL-OF (V)
    DISPLAY "REWRITE " FS
    CLOSE G
    OPEN INPUT G
    READ G
    IF N = N"WXYZ"
        DISPLAY "READ " FS " NATIONAL WXYZ"
    ELSE
        DISPLAY "READ " FS " OTHER"
    END-IF
    CLOSE G
    STOP RUN.
