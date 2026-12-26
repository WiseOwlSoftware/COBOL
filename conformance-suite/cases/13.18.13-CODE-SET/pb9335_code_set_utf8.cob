*>--- conformance-case
*> id: pb9335_code_set_utf8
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
*> 12.3.7.4 GR7 g: the characters of a UTF-8 alphabet are those of the UCS in their UTF-8 form, so U+0041 is 41, U+00E9 is C3A9
*> and U+20AC is E282AC. The record holds these three characters.
*>   MEDIUM - the first six bytes of the same file, read through B1, which has no CODE-SET clause.
*>   READ - the first file gives the native characters back.
*> Why it can fail: the native UTF-16 codes reach the medium, or the clause is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9335U8.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET NAT-SET FOR NATIONAL IS UTF-8.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "pb9335u8.dat" ORGANIZATION IS SEQUENTIAL.
    SELECT B1 ASSIGN TO "pb9335u8.dat" ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F1 CODE-SET FOR NATIONAL IS NAT-SET.
01 F1-REC PIC N(3).
FD B1.
01 B1-REC PIC X(6).
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F1.
    MOVE NX"004100E920AC" TO F1-REC.
    WRITE F1-REC.
    CLOSE F1.
    OPEN INPUT B1.
    READ B1 AT END DISPLAY "NO RECORD" END-READ.
    IF B1-REC = X"41C3A9E282AC"
        DISPLAY "MEDIUM UTF-8"
    ELSE
        DISPLAY "MEDIUM OTHER CODES"
    END-IF.
    CLOSE B1.
    OPEN INPUT F1.
    MOVE N"zzz" TO F1-REC.
    READ F1 AT END DISPLAY "NO RECORD" END-READ.
    IF F1-REC = NX"004100E920AC"
        DISPLAY "READ THE SAME CHARACTERS"
    ELSE
        DISPLAY "READ OTHER CHARACTERS"
    END-IF.
    CLOSE F1.
    STOP RUN.
