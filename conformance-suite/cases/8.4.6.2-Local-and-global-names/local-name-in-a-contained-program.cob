*>--- conformance-case
*> id: local-name-in-a-contained-program
*> rules: [SR-8.4.6.2.1-p1, GR-13.18.27.4-1]
*> flag: {kind: syntax, at: {from: 2023}, why: "the entry has no GLOBAL clause, which the source text shows"}
*> control: global-name-in-a-contained-program
*> source-format: free
*>---
*> §2023:8.4.6.2.1 p1: "A local name may be referenced only in the source element in which it is declared."
*> LOC is a data item of the containing program and has no GLOBAL clause, so its name is local (§2023:8.4.6.2.2). The marked
*> statement of the contained program references it, and no other program declares the name.
*> Fails if a contained program sees the local names of its container.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8LL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 LOC PIC X(3) VALUE "ABC".
PROCEDURE DIVISION.
MAIN-P.
    CALL "S23R8LI".
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23R8LI.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY LOC. *> <<
    GOBACK.
END PROGRAM S23R8LI.
END PROGRAM S23R8LL.
