*>--- conformance-case
*> id: pb4551_open_no_rewind_per_file
*> rules: [FMT-14.9.27.2, SR-14.9.27.3-5, GR-14.9.27.4-11, 2014-SR-14.9.26.2-4, 2014-GR-14.9.26.3-9]
*> accept: {from: 2014}
*> requires: [A.3-33]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4551, PB4613. Fails on the fault that record is of: OPEN OUTPUT F1 WITH NO REWIND F2 is a syntax error; NO
*> REWIND is accepted only after the last file-name.
*> The program is legal and displays `OPEN 07 00`: F-ONE's NO REWIND does not apply to a disk file, so it is ignored and that
*> OPEN sets I-O status '07'; F-TWO opens with '00'. the OPEN format with a NO REWIND phrase per file-name is unchanged from
*> COBOL 1985 into 2023, so it is in 2014.
*> §2023:14.9.27.2: "file-name-1 [ WITH NO REWIND ] }"
*> §2023:14.9.27.3: "The NO REWIND phrase may be specified only for sequential files"
*> §2023:14.9.27.4: "The NO REWIND phrase will be ignored if it does not apply to the storage medium on which the file
*> resides"
*> §2023:14.9.27.4: "If the NO REWIND phrase is ignored, the OPEN statement is successful and the I-O status associated with
*> file-name-1 is set to '07'"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4551FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
SELECT F-ONE ASSIGN TO "open1a.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST1.
SELECT F-TWO ASSIGN TO "open1b.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST2.
DATA DIVISION.
FILE SECTION.
FD F-ONE.
01 R-ONE PIC X(4).
FD F-TWO.
01 R-TWO PIC X(4).
WORKING-STORAGE SECTION.
01 ST1 PIC XX.
01 ST2 PIC XX.
PROCEDURE DIVISION.
OPEN OUTPUT F-ONE WITH NO REWIND F-TWO
DISPLAY "OPEN " ST1 " " ST2
CLOSE F-ONE F-TWO
STOP RUN.
