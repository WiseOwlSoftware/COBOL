*>--- conformance-case
*> id: occurs-dynamic-two-levels-below-a-constant-record
*> rules: [SR-13.18.38.3-33, 2014-SR-13.18.38.2-33]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: occurs-dynamic-two-levels-below-a-constant-record-control
*> requires: [A.4.4]
*> source-format: free
*>---
*> §2023:13.18.38.3 SR33 and §2014:13.18.38.2 SR33: "The dynamic-capacity-table format of the OCCURS clause shall not be
*> specified in any data item described with the CONSTANT RECORD clause or any data item subordinate to a data item
*> described with the CONSTANT RECORD clause." T is subordinate to the group G, which is subordinate to the constant
*> record C.
*> A compiler that asks only the entry directly above T for the clause accepts the line.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7D2CR1X.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C CONSTANT RECORD.
   05 G.
      10 T PIC X OCCURS DYNAMIC VALUE "A". *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
