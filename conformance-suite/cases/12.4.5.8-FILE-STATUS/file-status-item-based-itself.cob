*>--- conformance-case
*> id: file-status-item-based-itself
*> rules: [SR-12.4.5.8.3-4]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: file-status-item-based-itself-control
*> source-format: free
*>---
*> §2023:12.4.5.8.3 SR4: "Data-name-1 shall not be subject to a BASED clause in its data description." FS-1 has the
*> clause in its own entry (in pb7693-file-status-based the group has it).
*> Fails if only the groups above data-name-1 are looked at.
IDENTIFICATION DIVISION.
PROGRAM-ID. M12FSB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "M12FSB.DAT" FILE STATUS IS FS-1. *> <<
DATA DIVISION.
FILE SECTION.
FD F.
01 R PIC X(10).
WORKING-STORAGE SECTION.
01 FS-1 PIC XX BASED.
PROCEDURE DIVISION.
MAIN-P.
    STOP RUN.
