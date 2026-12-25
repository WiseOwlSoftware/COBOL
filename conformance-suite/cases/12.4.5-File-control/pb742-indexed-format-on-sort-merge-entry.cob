*>--- conformance-case
*> id: pb742-indexed-format-on-sort-merge-entry
*> rules: [SR-12.4.5.2-8, 2014-FMT-12.4.4.1, 2014-SR-12.4.4.2-8,
*>    2002-SR-12.3.4.2-9]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb742-indexed-format-on-sort-merge-entry-control
*> source-format: free
*>---
*> §2023:12.4.5.2 SR8 - "The associated file description entry shall not be a sort-merge file
*> description entry": the entry is a whole one of Format 1, the indexed format, and SD describes
*> its file. The control differs in FD alone.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB742SDIX.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT SRT ASSIGN TO "pb742sdix.tmp" ORGANIZATION IS INDEXED *> <<
        RECORD KEY IS SR-KEY.
DATA DIVISION.
FILE SECTION.
SD SRT.
01 SR-REC.
   05 SR-KEY PIC X(5).
   05 SR-DATA PIC X(5).
PROCEDURE DIVISION.
MAIN.
    DISPLAY "UNREACHED"
    STOP RUN.
