*>--- conformance-case
*> id: pb9335_select_when_code_set_ucs4
*> rules: [GR-13.18.13.4-4, 2014-GR-13.18.13.3-4,
*>    2002-GR-13.16.13.3-4]
*> accept: {from: 2002}
*> requires: [A.3-27, A.4.8]
*> source-format: free
*> constructs: [select-when-clause-2002]
*>---
*> ISO/IEC 1989:2023 13.18.13.4 GR4: with SELECT WHEN clauses, "Alphabet-name-2 is used for code-set conversion of each data item
*> described with usage national in the selected record description entry." Both items of the entry that the first character selects are
*> national: a character "B" and the two-digit unsigned number 07, whose national digits are U+0030 and U+0037.
*>   MEDIUM - the same file read through B1, which has no CODE-SET clause: 42, 30 and 37 in UCS-4, in one of the two orders of the bytes.
*>   READ - the record read back has the entry's items.
*> Why it can fail: the items of the selected entry stay in UTF-16, or only the first of them is converted.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9335SW.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET NAT-SET FOR NATIONAL IS UCS-4.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "pb9335sw.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT B1 ASSIGN TO "pb9335sw.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F1 CODE-SET FOR NATIONAL IS NAT-SET.
01 REC-A SELECT WHEN IS-A.
    05 A-KEY PIC N.
        88 IS-A VALUE N"A".
    05 A-TXT PIC N(2).
01 REC-B SELECT WHEN OTHER.
    05 B-KEY PIC N.
    05 B-NUM PIC 9(2) USAGE NATIONAL.
FD B1.
01 B1-REC PIC X(12).
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F1.
    MOVE N"B" TO B-KEY.
    MOVE 7 TO B-NUM.
    WRITE REC-B.
    CLOSE F1.
    OPEN INPUT B1.
    READ B1 AT END DISPLAY "NO RECORD" END-READ.
    IF B1-REC = X"000000420000003000000037" OR B1-REC = X"420000003000000037000000"
        DISPLAY "MEDIUM UCS-4"
    ELSE
        DISPLAY "MEDIUM OTHER CODES"
    END-IF.
    CLOSE B1.
    OPEN INPUT F1.
    MOVE N"zzz" TO REC-A.
    READ F1 AT END DISPLAY "NO RECORD" END-READ.
    IF B-KEY = N"B" AND B-NUM = 7
        DISPLAY "READ B 07"
    ELSE
        DISPLAY "READ OTHER CONTENT"
    END-IF.
    CLOSE F1.
    STOP RUN.
