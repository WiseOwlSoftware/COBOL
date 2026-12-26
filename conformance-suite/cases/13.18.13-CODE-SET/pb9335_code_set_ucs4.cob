*>--- conformance-case
*> id: pb9335_code_set_ucs4
*> rules: [GR-13.18.13.4-1, GR-13.18.13.4-2, GR-13.18.13.4-6,
*>    2014-GR-13.18.13.3-1, 2014-GR-13.18.13.3-2, 2014-GR-13.18.13.3-6,
*>    2002-GR-13.16.13.3-1, 2002-GR-13.16.13.3-2, 2002-GR-13.16.13.3-6]
*> accept: {from: 2002}
*> requires: [A.3-27]
*> source-format: free
*>---
*> ISO/IEC 1989:2023 13.18.13.4 GR6: "b) On output, each native coded character in the record is replaced for the storage medium
*> with its associated coded character as defined in the alphabet being used", and "a) On input, each coded character from the storage
*> medium is replaced with its associated native coded character as defined in the alphabet being used."
*> 12.3.7.4 GR7 f: the characters of a UCS-4 alphabet are those of the UCS in their four-octet form, so "A" is 00000041 and "B"
*> 00000042, in one of the two orders of the bytes, which the rule leaves open.
*>   MEDIUM - the same file read through B1, which has no CODE-SET clause: its bytes are the coded characters.
*>   READ - the first file gives the native characters back.
*> Why it can fail: the native UTF-16 codes reach the medium (00410042, or 41004200), or the clause is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9335U4.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET NAT-SET FOR NATIONAL IS UCS-4.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "pb9335u4.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT B1 ASSIGN TO "pb9335u4.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F1 CODE-SET FOR NATIONAL IS NAT-SET.
01 F1-REC PIC N(2).
FD B1.
01 B1-REC PIC X(8).
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F1.
    MOVE N"AB" TO F1-REC.
    WRITE F1-REC.
    CLOSE F1.
    OPEN INPUT B1.
    READ B1 AT END DISPLAY "NO RECORD" END-READ.
    IF B1-REC = X"0000004100000042" OR B1-REC = X"4100000042000000"
        DISPLAY "MEDIUM UCS-4"
    ELSE
        DISPLAY "MEDIUM OTHER CODES"
    END-IF.
    CLOSE B1.
    OPEN INPUT F1.
    MOVE N"zz" TO F1-REC.
    READ F1 AT END DISPLAY "NO RECORD" END-READ.
    IF F1-REC = N"AB"
        DISPLAY "READ AB"
    ELSE
        DISPLAY "READ OTHER CHARACTERS"
    END-IF.
    CLOSE F1.
    STOP RUN.
