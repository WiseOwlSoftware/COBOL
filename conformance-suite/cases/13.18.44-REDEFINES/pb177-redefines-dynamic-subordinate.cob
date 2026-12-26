*>--- conformance-case
*> id: pb177-redefines-dynamic-subordinate
*> rules: [SR-13.18.44.3-17, 2014-SR-13.18.44.2-17]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: pb177-redefines-dynamic-subordinate-control
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2023:13.18.44.3 SR17 and §2014:13.18.44.2 SR17: "Neither data-name-2 nor the subject of the entry shall be a
*> variable-length group or a dynamic-length elementary item." The subject B is a variable-length group by its
*> dynamic-capacity table: such a group has "at least one dynamic-length elementary item or
*> dynamic-capacity table as a subordinate item" (§2023:8.5.1.12.1, §2014:8.5.1.9).
*> A compiler that looks for a dynamic-length elementary item only accepts the entry.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2RDFX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(20).
01 B REDEFINES A. *> <<
   05 T PIC X(3) OCCURS DYNAMIC FROM 1 TO 5.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
