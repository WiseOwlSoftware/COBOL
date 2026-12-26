*>--- conformance-case
*> id: flag_14_write_of_a_file_without_linage
*> rules: [GR-7.3.15.4-4]
*> accept: {from: 2023}
*> requires: [A.4.11]
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 m: "WRITE-END-OF-PAGE. A WRITE statement that allows an END-OF-PAGE phrase when the END-OF-PAGE phrase is
*> not specified shall be flagged." The phrase needs a LINAGE clause in the file description entry (§2023:14.9.51.3 SR19).
*> The file has no LINAGE clause: the statement allows no END-OF-PAGE phrase.
*> The control of flag_14_write_of_a_file_with_linage, which fails when the
*> marked line is flagged here too.
IDENTIFICATION DIVISION.
PROGRAM-ID. F14WNL.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "f14wnl.dat".
DATA DIVISION.
FILE SECTION.
FD F1.
01 F1-R PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT F1
    MOVE "LINE1" TO F1-R
>>FLAG-14 WRITE-END-OF-PAGE ON
    WRITE F1-R *> <<
    CLOSE F1
    DISPLAY "WRITTEN"
    STOP RUN.
