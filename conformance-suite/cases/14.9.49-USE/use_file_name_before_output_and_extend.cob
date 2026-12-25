*>--- conformance-case
*> id: use_file_name_before_output_and_extend
*> rules: [GR-14.9.49.4-5, GR-14.9.49.4-6, 2014-GR-14.9.45.3-5,
*>    2014-GR-14.9.45.3-6, 2002-GR-14.8.45.3-5, 2002-GR-14.8.45.3-6]
*> accept: {from: 2002}
*> requires: [A.3-34, A.4.7]
*> source-format: free
*>---
*> §2023:14.9.49.4 GR5 (§2014:14.9.45.3 GR5, §2002:14.8.45.3 GR5): "a USE
*> statement specifying file-name-1 takes precedence over any USE statements
*> specifying an INPUT, OUTPUT, I-O, or EXTEND phrase". GR6: the procedure of
*> OUTPUT is executed for any file open in the output mode "or in the process
*> of being opened in the output mode", except those named in another USE
*> statement, and the one of EXTEND in the same way.
*> The USE statements for the modes stand before the one that names IX, so a
*> compiler that takes the first one that fits the mode shows another line.
*> A WRITE statement with a key lower than the one before it has the I-O
*> status 21 in the output and in the extend mode, which is not fatal.
*>   IX in the output mode and in the extend mode: the procedure of IX.
*>   IY, named in no USE statement, in the extend mode: that of EXTEND.
*>   F2, in the process of being opened in the output mode while the file
*>   connector F1 has the same physical file open: I-O status 61, not fatal,
*>   and the procedure of OUTPUT.
IDENTIFICATION DIVISION.
PROGRAM-ID. USEFNOE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT IX ASSIGN TO "usefnoe-x.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS SEQUENTIAL RECORD KEY IS IX-K FILE STATUS IS FS.
    SELECT IY ASSIGN TO "usefnoe-y.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS SEQUENTIAL RECORD KEY IS IY-K FILE STATUS IS FS.
    SELECT F1 ASSIGN TO "usefnoe-f.dat" ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL SHARING WITH ALL OTHER.
    SELECT F2 ASSIGN TO "usefnoe-f.dat" ORGANIZATION IS SEQUENTIAL
        LOCK MODE IS MANUAL SHARING WITH ALL OTHER
        FILE STATUS IS FS.
DATA DIVISION.
FILE SECTION.
FD IX.
01 IX-REC.
   05 IX-K PIC X.
   05 IX-D PIC X.
FD IY.
01 IY-REC.
   05 IY-K PIC X.
   05 IY-D PIC X.
FD F1.
01 F1-REC PIC X.
FD F2.
01 F2-REC PIC X.
WORKING-STORAGE SECTION.
01 FS PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D-OUT SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON OUTPUT.
D-OUT-P.
    DISPLAY "OUTPUT " FS.
D-EXT SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
D-EXT-P.
    DISPLAY "EXTEND " FS.
D-IX SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON IX.
D-IX-P.
    DISPLAY "FILE IX " FS.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT IX
    WRITE IX-REC FROM "2a"
    DISPLAY "IX OUTPUT"
    WRITE IX-REC FROM "1b"
    CLOSE IX
    OPEN EXTEND IX
    WRITE IX-REC FROM "5c"
    DISPLAY "IX EXTEND"
    WRITE IX-REC FROM "4d"
    CLOSE IX
    OPEN OUTPUT IY
    WRITE IY-REC FROM "2a"
    CLOSE IY
    OPEN EXTEND IY
    WRITE IY-REC FROM "5c"
    DISPLAY "IY EXTEND"
    WRITE IY-REC FROM "4d"
    CLOSE IY
    OPEN OUTPUT F1
    DISPLAY "F2 OPEN OUTPUT"
    OPEN OUTPUT F2
    CLOSE F1
    DISPLAY "END"
    STOP RUN.
