*>--- conformance-case
*> id: format_record_less_slice_code_set_statuses
*> rules: [GR-13.18.24.4-2, GR-13.18.13.4-6, GR-13.18.24.4-9, GR-9.1.13.4-1, GR-9.1.13.7-6]
*> accept: {from: 2023}
*> constructs: [format-clause-2002]
*> source-format: free
*> portable: unverified
*>---
*> A FORMAT file with no record description entry formats a reference-modified WRITE FROM or READ INTO operand as the item reference modification
*> creates, alphanumeric (13.18.24.4 GR2 c; 8.4.3.3.4 GR5, GR6), its characters converted by the CODE-SET alphabet (13.18.13.4 GR6). STANDARD-1 is
*> ISO/IEC 646, with no code for E9 hex: the WRITE of a slice holding it is unsuccessful, status 91 for a record sequential file (9.1.13.11) and 71
*> for a line sequential one (14.9.51.4 GR23), and writes nothing, so the next WRITE answers 00 and is the file's one record. The READ INTO a slice
*> restores the record's characters into the slice alone (GR9); the next READ, with an AT END phrase, finds no next record (9.1.13.4 GR1: status 10)
*> and leaves the slice as it was; a READ after it is status 46 (9.1.13.7 GR6). No USE declarative is declared: the FILE STATUS item reports each.
*> Why it can fail: the character written as a substitute with status 00, the record read back un-restored, or the slice's neighbors overwritten.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTRMCS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    ALPHABET ISO646 IS STANDARD-1.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "FMTRMCS.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
    SELECT L ASSIGN TO "FMTRMCL.dat" ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS LS.
DATA DIVISION.
FILE SECTION.
FD F RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER DATA CODE-SET IS ISO646.
FD L RECORD IS VARYING IN SIZE FROM 1 TO 100 CHARACTERS
    FORMAT CHARACTER DATA CODE-SET IS ISO646.
WORKING-STORAGE SECTION.
01 FS PIC XX.
01 LS PIC XX.
01 WS-T PIC X(6).
01 WS-IN PIC X(6) VALUE ALL ".".
PROCEDURE DIVISION.
MAIN.
    MOVE X"5841E9424359" TO WS-T.
    OPEN OUTPUT F.
    WRITE FILE F FROM WS-T(2:3).
    DISPLAY "WRITE " FS.
    OPEN OUTPUT L.
    WRITE FILE L FROM WS-T(2:3).
    DISPLAY "WRITE L " LS.
    CLOSE L.
    MOVE "XABCDY" TO WS-T.
    WRITE FILE F FROM WS-T(2:3).
    DISPLAY "WRITE AGAIN " FS.
    CLOSE F.
    OPEN INPUT F.
    READ F INTO WS-IN(2:3) AT END DISPLAY "UNEXPECTED AT END" END-READ.
    DISPLAY "READ " FS " [" WS-IN "]".
    MOVE ALL "." TO WS-IN.
    READ F INTO WS-IN(2:3) AT END DISPLAY "AT END " FS " [" WS-IN "]" END-READ.
    READ F INTO WS-IN(2:3).
    DISPLAY "READ PAST END " FS.
    CLOSE F.
    STOP RUN.
