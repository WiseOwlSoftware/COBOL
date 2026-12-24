*>--- conformance-case
*> id: pb4553_reports_are
*> rules: [SR-13.18.46.3-1, 2014-SR-13.18.46.2-1]
*> accept: {from: 2014}
*> output-file: {name: pb4553.txt, expected: pb4553_reports_are_file.txt}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4553, PB4613. Fails on the fault that record is of: the REPORT clause spelled REPORTS ARE is refused.
*> The program is legal; it prints `DONE` and writes one report line `ONE` to pb4553.txt.
*> §2023:13.18.46.2: "REPORTS ARE". The general format offers `REPORT IS` or `REPORTS ARE`, each followed by one or more
*> report-names.
*> §2023:13.18.46.3: "Each report-name-1 shall be the subject of a report description entry in the report section of the same
*> source element.". R1 and R2 each have an RD.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4553FN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RPTF ASSIGN TO "pb4553.txt".
DATA DIVISION.
FILE SECTION.
FD RPTF
    REPORTS ARE R1 R2.
REPORT SECTION.
RD R1 PAGE LIMIT 10.
01 D1 TYPE DETAIL LINE 1.
   05 COLUMN 1 PIC X(3) VALUE "ONE".
RD R2 PAGE LIMIT 10.
01 D2 TYPE DETAIL LINE 1.
   05 COLUMN 1 PIC X(3) VALUE "TWO".
PROCEDURE DIVISION.
    OPEN OUTPUT RPTF
    INITIATE R1
    GENERATE D1
    TERMINATE R1
    CLOSE RPTF
    DISPLAY "DONE"
    STOP RUN.
