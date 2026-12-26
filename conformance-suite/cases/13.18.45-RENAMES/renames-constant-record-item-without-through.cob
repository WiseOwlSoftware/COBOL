*>--- conformance-case
*> id: renames-constant-record-item-without-through
*> rules: [SR-13.18.45.3-6, 2014-SR-13.18.45.2-6]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: renames-constant-record-item-without-through-control
*> source-format: free
*>---
*> §2023:13.18.45.3 SR6 and §2014:13.18.45.2 SR6: "Neither data-name-2 nor data-name-3 shall refer to an entry within a
*> record whose data description entry includes the CONSTANT RECORD clause." The RENAMES clause has data-name-2 alone. A
*> is subordinate to the group G of the constant record R.
*> A compiler that makes the check for the THROUGH phrase only, or asks the entry directly above A, accepts the line.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2RENX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 R CONSTANT RECORD.
   05 G.
      10 A PIC X(2) VALUE "AB".
   05 B PIC X(2) VALUE "CD".
66 X1 RENAMES A. *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
