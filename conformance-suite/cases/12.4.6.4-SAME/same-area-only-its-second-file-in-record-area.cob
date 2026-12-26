*>--- conformance-case
*> id: same-area-only-its-second-file-in-record-area
*> rules: [SR-12.4.6.4.3-9, 2014-SR-12.4.6.2-9, 2002-SR-12.3.6.2-9]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: same-area-only-its-second-file-in-record-area-control
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:12.4.6.4.3 SR9 (§2014:12.4.6.2 SR9, §2002:12.3.6.2 SR9): "If one or more file-names specified in a file-area format SAME clause are
*> also specified in a record-area format SAME clause, all of the file-names specified in the file-area format SAME clause shall also
*> be specified in the record-area format SAME clause."
*> F2, the second file-name of the file-area clause, is in the record-area clause and F1, the first, is not. A compiler that looks for
*> the first file-name only, and checks nothing when that one is not in the record-area clause, accepts the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7ESA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "P7ESA1.DAT".
    SELECT F2 ASSIGN TO "P7ESA2.DAT".
    SELECT F3 ASSIGN TO "P7ESA3.DAT".
I-O-CONTROL.
    SAME AREA FOR F1 F2
    SAME RECORD AREA FOR F2 F3. *> <<
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-REC PIC X(6).
FD F2.
01 F2-REC PIC X(6).
FD F3.
01 F3-REC PIC X(6).
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "RUN"
    STOP RUN.
