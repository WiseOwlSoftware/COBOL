*>--- conformance-case
*> id: scr-sr-using-linage-counter
*> rules: [2002-SR-13.16.59.2-3, 2014-SR-13.18.61.2-3, SR-13.18.61.3-3,
*>    2002-SR-8.4.2.13.2-1, 2014-SR-8.4.2.14.2-1, SR-8.4.3.14.3-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-using-linage-counter-control
*> requires: [A.4.2, A.4.11]
*> source-format: free
*>---
*> §2002:8.4.2.13.2 SR1: "LINAGE-COUNTER may be referenced only in procedure division statements." and
*> §2002:13.16.59.2 SR3: "Identifier-1 shall be defined in the file, working-storage, local-storage, or linkage
*> section." A refusal: the USING clause of a screen description entry, which is in the data division, names
*> LINAGE-COUNTER, the line counter of the one file with a LINAGE clause. Both rules refuse it: the clause is no
*> statement, and no section defines the counter. Nothing else in the program is wrong. A compiler that accepts it
*> fails.
*> The later texts have the same rules: §2014:8.4.2.14.2 SR1, §2014:13.18.61.2 SR3, §2023:8.4.3.14.3 SR1,
*> §2023:13.18.61.3 SR3. From 2014 the second one goes on to refuse a variable-length group, which the counter is not.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRLC3X.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT PRT ASSIGN TO "SRLC3X.txt".
DATA DIVISION.
FILE SECTION.
FD  PRT LINAGE IS 10 LINES.
01  PRT-REC PIC X(20).
WORKING-STORAGE SECTION.
01  WS-A PIC 9(3) VALUE 1.
SCREEN SECTION.
01  SCR.
    05  LINE 1 COLUMN 1 PIC 9(3) USING LINAGE-COUNTER. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
