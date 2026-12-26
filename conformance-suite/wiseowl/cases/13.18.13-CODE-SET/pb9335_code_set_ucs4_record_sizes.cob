*>--- conformance-case
*> id: pb9335_code_set_ucs4_record_sizes
*> rules: [DOC-A.3-27, DOC-A.1-146, GR-13.18.13.4-6, GR-13.18.43.4-2]
*> accept: {from: 2002}
*> requires: [A.3-27]
*> source-format: free
*>---
*> docs/conformance/2/DOC-A.3-27.md: a record of a file with a UCS-4 alphabet has 4 bytes on the medium for each national position of the
*> record area, the coded characters first and spaces of the set after them; a character that is no character of the set is refused '91'.
*>   FIXED - the character U+1F600 is two positions of the record area and one coded character, so a record of four positions that holds it and
*>     "A" and a space is 16 bytes on the medium; the record after it stands 16 bytes on.
*>   REWRITE - a record is replaced in place by one whose coded characters have other sizes, and the next one is unchanged.
*>   LONE - half of a surrogate pair is no character: the WRITE is unsuccessful and the file has no third record.
*>   VARYING - the frame of a variable-length record holds the length on the medium; the record read has the length in the record area.
*>   PREVIOUS - the second record is found again from the end of the file.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9335S4.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET NAT-SET FOR NATIONAL IS UCS-4.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "pb9335_code_set_ucs4_record_sizes.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT B1 ASSIGN TO "pb9335_code_set_ucs4_record_sizes.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT V1 ASSIGN TO "pb9335_code_set_ucs4_record_sizes-v.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD F1 CODE-SET FOR NATIONAL IS NAT-SET.
01 F1-REC PIC N(4).
FD B1.
01 B1-REC PIC X(16).
FD V1 RECORD IS VARYING IN SIZE FROM 2 TO 8 CHARACTERS DEPENDING ON V-LEN
    CODE-SET FOR NATIONAL IS NAT-SET.
01 V1-REC PIC N(4).
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 V-LEN PIC 9(2).
PROCEDURE DIVISION.
MAIN-PARA.
    OPEN OUTPUT F1.
    MOVE NX"0041D83DDE000020" TO F1-REC.
    WRITE F1-REC.
    DISPLAY "WRITE 1 " FS.
    MOVE N"wxyz" TO F1-REC.
    WRITE F1-REC.
    DISPLAY "WRITE 2 " FS.
    MOVE NX"0041D83D00410041" TO F1-REC.
    WRITE F1-REC.
    DISPLAY "WRITE LONE " FS.
    CLOSE F1.
    OPEN INPUT B1.
    READ B1.
    IF B1-REC = X"000000410001F6000000002000000020"
        DISPLAY "MEDIUM 1 OK"
    ELSE
        DISPLAY "MEDIUM 1 " "DIFFERS"
    END-IF.
    READ B1.
    IF B1-REC = X"0000007700000078000000790000007A"
        DISPLAY "MEDIUM 2 OK"
    ELSE
        DISPLAY "MEDIUM 2 " "DIFFERS"
    END-IF.
    READ B1.
    DISPLAY "MEDIUM 3 " FS.
    CLOSE B1.
    OPEN I-O F1.
    READ F1.
    IF F1-REC = NX"0041D83DDE000020" DISPLAY "READ 1 OK" ELSE DISPLAY "READ 1 DIFFERS" END-IF.
    MOVE NX"20AC20AC20AC00E9" TO F1-REC.
    REWRITE F1-REC.
    DISPLAY "REWRITE " FS.
    CLOSE F1.
    OPEN INPUT F1.
    READ F1.
    IF F1-REC = NX"20AC20AC20AC00E9" DISPLAY "REWRITTEN OK" ELSE DISPLAY "REWRITTEN DIFFERS" END-IF.
    READ F1.
    IF F1-REC = N"wxyz" DISPLAY "READ 2 OK" ELSE DISPLAY "READ 2 DIFFERS" END-IF.
    READ F1 AT END DISPLAY "END " FS END-READ.
    CLOSE F1.
    OPEN OUTPUT V1.
    MOVE NX"20AC00410042D83D" TO V1-REC.
    MOVE 6 TO V-LEN.
    WRITE V1-REC.
    DISPLAY "VARYING WRITE 1 " FS.
    MOVE NX"00E9004100420043" TO V1-REC.
    MOVE 2 TO V-LEN.
    WRITE V1-REC.
    DISPLAY "VARYING WRITE 2 " FS.
    CLOSE V1.
    OPEN I-O V1.
    READ V1.
    DISPLAY "VARYING 1 " FS " " V-LEN.
    IF V1-REC(1:3) = NX"20AC00410042" DISPLAY "SAME" ELSE DISPLAY "DIFFERS" END-IF.
    MOVE N"abc" TO V1-REC.
    REWRITE V1-REC.
    DISPLAY "VARYING REWRITE " FS.
    READ V1.
    DISPLAY "VARYING 2 " FS " " V-LEN.
    IF V1-REC(1:1) = NX"00E9" DISPLAY "SAME" ELSE DISPLAY "DIFFERS" END-IF.
    READ V1 PREVIOUS.
    DISPLAY "PREVIOUS " FS " " V-LEN.
    IF V1-REC(1:3) = N"abc" DISPLAY "SAME" ELSE DISPLAY "DIFFERS" END-IF.
    CLOSE V1.
    STOP RUN.
