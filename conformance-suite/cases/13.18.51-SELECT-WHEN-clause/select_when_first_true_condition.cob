*>--- conformance-case
*> id: select_when_first_true_condition
*> rules: [2014-GR-13.18.51.3-3, GR-13.18.51.4-3,
*>    2002-GR-13.16.49.3-3]
*> accept: {from: 2002}
*> requires: [A.3-23, A.4.8, A.4.13]
*> source-format: free
*>---
*> §2023:13.18.51.4 GR3: "The condition-name condition specified in a
*> SELECT WHEN clause is evaluated for each record description entry, in
*> the order the record description entries are written, until the
*> evaluation is true. When the evaluation is true, the associated record
*> description entry is selected for use with the CODE-SET and FORMAT
*> clauses." The rule is §2014:13.18.51.3 GR3 and §2002:13.16.49.3 GR3.
*> Both conditions of F and both of G are true for the key A. F has the
*> description with a packed number first, so FORMAT writes the number as
*> characters, and H, whose one description has a packed number too, reads
*> -12345. G has the description without a number first: the bytes of the
*> number are written as they are, and T, which has no number, reads them
*> back the same. A compiler that takes the last true condition writes the
*> bytes in F and characters in G, and prints neither line.
IDENTIFICATION DIVISION.
PROGRAM-ID. SWFIRST.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "swfirst1.dat" ORGANIZATION SEQUENTIAL.
    SELECT H ASSIGN TO "swfirst1.dat" ORGANIZATION SEQUENTIAL.
    SELECT G ASSIGN TO "swfirst2.dat" ORGANIZATION SEQUENTIAL.
    SELECT T ASSIGN TO "swfirst2.dat" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD  F RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS FORMAT CHARACTER NUMERIC DATA.
01  F-NUM SELECT WHEN F-A.
    05  F-K PIC X.
        88  F-A VALUE "A".
    05  F-N PIC S9(5) PACKED-DECIMAL.
01  F-TXT SELECT WHEN F-AB.
    05  F-K2 PIC X.
        88  F-AB VALUE "A" "B".
    05  F-X PIC X(3).
FD  H RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS FORMAT CHARACTER NUMERIC DATA.
01  H-NUM.
    05  H-K PIC X.
    05  H-N PIC S9(5) PACKED-DECIMAL.
FD  G RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS FORMAT CHARACTER NUMERIC DATA.
01  G-TXT SELECT WHEN G-AB.
    05  G-K2 PIC X.
        88  G-AB VALUE "A" "B".
    05  G-X PIC X(3).
01  G-NUM SELECT WHEN G-A.
    05  G-K PIC X.
        88  G-A VALUE "A".
    05  G-N PIC S9(5) PACKED-DECIMAL.
FD  T RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS FORMAT CHARACTER NUMERIC DATA.
01  T-TXT PIC X(4).
WORKING-STORAGE SECTION.
01  W.
    05  W-K PIC X VALUE "A".
    05  W-N PIC S9(5) PACKED-DECIMAL VALUE -12345.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F
    WRITE FILE F FROM W
    CLOSE F
    OPEN INPUT H
    READ H AT END DISPLAY "NO RECORD" END-READ
    IF H-K = "A" AND H-N = -12345 DISPLAY "NUMBER IN CHARACTERS" ELSE DISPLAY "OTHER FORM" END-IF
    CLOSE H
    OPEN OUTPUT G
    WRITE FILE G FROM W
    CLOSE G
    OPEN INPUT T
    READ T AT END DISPLAY "NO RECORD" END-READ
    IF T-TXT = W DISPLAY "THE SAME BYTES" ELSE DISPLAY "OTHER BYTES" END-IF
    CLOSE T
    STOP RUN.
