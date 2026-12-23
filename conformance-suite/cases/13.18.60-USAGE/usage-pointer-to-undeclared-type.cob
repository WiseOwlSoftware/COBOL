*>--- conformance-case
*> id: usage-pointer-to-undeclared-type
*> rules: [FMT-13.18.60.2, GR-13.18.60.4-23, 2002-FMT-13.16.58.1,
*>    2002-GR-13.16.58.3-15, 2014-FMT-13.18.60.1, 2014-GR-13.18.60.3-22]
*> source-format: free
*> portable: unverified
*>---
*> POINTER [ TO type-name-1 ]; 8.3.2.2.30: "A type-name identifies a
*> type declaration specified by a data description entry." NOSUCH
*> identifies none.
identification division. program-id. PTRNTY.
data division. working-storage section.
01 p1t typedef usage pointer to nosuch.
01 v type p1t.
procedure division.
p1. if v = null display "SHOULD NOT COMPILE". stop run.
