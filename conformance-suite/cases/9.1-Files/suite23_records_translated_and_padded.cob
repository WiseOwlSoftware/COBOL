*>--- conformance-case
*> id: suite23_records_translated_and_padded
*> rules: [GR-9.1.1-p6]
*> accept: {from: 2023}
*> requires: [A.3-15, A.3-23, A.3-27, A.3-34, A.4.8]
*> source-format: free
*>---
*> §2023:9.1.1: "When a logical record is transferred to or from a physical unit, any translation required by
*> the presence of a CODE-SET or FORMAT clause in the file description is accomplished. Padding characters
*> are added or deleted as necessary."
*> FN and FR, two connectors of one physical file, have the same FORMAT NUMERIC clause: "Data items selected
*> for formatting are restored to the same internal representation when read with the same FORMAT clause"
*> (§2023:13.18.24.4 GR11), and "Output formatting does not appear in the record area" (GR8). So the binary
*> and packed items read back with the values written, and FN's record area still holds them after the WRITE:
*> FN is named in a SAME RECORD AREA clause (with SH, which has no use here), without which the record is no
*> longer available there
*> (§2023:14.9.51.4 GR4). FORMAT may keep the internal representation (§2023:13.18.24.4 GR10), so the file's
*> own characters are not looked at.
*> CS has a CODE-SET clause: each character is replaced by its associated one on output and again on input
*> (§2023:13.18.13.4 GR6), so the record reads back as it was written.
*> LS is a line sequential file: "any spaces to the right of the rightmost non-space character are not
*> transferred" (§2023:14.9.51.4 GR21), and a READ fills the rest of the record area with spaces
*> (§2023:14.9.30.4 GR15). So the second, shorter record does not show the end of the first.
*> Fails if the translation is made in one direction only (other numbers), if it is seen in the record area,
*> if a character is translated in one direction only, or if no space is added on input (the second LS line ends
*> in D-LONG).
IDENTIFICATION DIVISION.
PROGRAM-ID. S23TRPA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET ALPHA-CS IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FN ASSIGN TO "S23TRPAN.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT FR ASSIGN TO "S23TRPAN.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT LS ASSIGN TO "S23TRPAL.DAT" ORGANIZATION IS LINE SEQUENTIAL.
    SELECT SH ASSIGN TO "S23TRPAH.DAT" ORGANIZATION IS SEQUENTIAL.
    SELECT CS ASSIGN TO "S23TRPAC.DAT" ORGANIZATION IS SEQUENTIAL.
I-O-CONTROL.
    SAME RECORD AREA FOR FN SH.
DATA DIVISION.
FILE SECTION.
FD FN RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS FORMAT NUMERIC DATA.
01 FN-REC.
    05 FN-B PIC S9(4) USAGE BINARY.
    05 FN-T PIC X(2).
    05 FN-P PIC S9(3)V99 USAGE PACKED-DECIMAL.
FD FR RECORD IS VARYING IN SIZE FROM 1 TO 40 CHARACTERS FORMAT NUMERIC DATA.
01 FR-REC.
    05 FR-B PIC S9(4) USAGE BINARY.
    05 FR-T PIC X(2).
    05 FR-P PIC S9(3)V99 USAGE PACKED-DECIMAL.
FD LS.
01 LS-REC PIC X(12).
FD SH.
01 SH-REC PIC X(20).
FD CS CODE-SET IS ALPHA-CS.
01 CS-REC PIC X(5).
WORKING-STORAGE SECTION.
01 ED-B PIC -(4)9.
01 ED-P PIC -(3)9.99.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT FN
    MOVE -1234 TO FN-B
    MOVE "TX" TO FN-T
    MOVE 45.67 TO FN-P
    WRITE FN-REC
    MOVE FN-B TO ED-B
    MOVE FN-P TO ED-P
    DISPLAY "RECORD AREA " ED-B " " FN-T " " ED-P
    CLOSE FN
    OPEN INPUT FR
    READ FR AT END DISPLAY "FR IS EMPTY" END-READ
    MOVE FR-B TO ED-B
    MOVE FR-P TO ED-P
    DISPLAY "READ        " ED-B " " FR-T " " ED-P
    CLOSE FR
    OPEN OUTPUT LS
    MOVE "RECORD-LONG" TO LS-REC
    WRITE LS-REC
    MOVE "SHORT" TO LS-REC
    WRITE LS-REC
    CLOSE LS
    OPEN INPUT LS
    PERFORM 2 TIMES
        READ LS AT END DISPLAY "LS HAS ENDED" END-READ
        DISPLAY "LS [" LS-REC "]"
    END-PERFORM
    CLOSE LS
    OPEN OUTPUT CS
    MOVE "Ab 19" TO CS-REC
    WRITE CS-REC
    CLOSE CS
    OPEN INPUT CS
    READ CS AT END MOVE "NONE" TO CS-REC END-READ
    DISPLAY "CS [" CS-REC "]"
    CLOSE CS
    STOP RUN.
