*>--- conformance-case
*> id: usage-pointer-to-data-name
*> rules: [FMT-13.18.60.2, GR-13.18.60.4-23, 2002-FMT-13.16.58.1,
*>    2002-GR-13.16.58.3-15, 2014-FMT-13.18.60.1, 2014-GR-13.18.60.3-22]
*> source-format: free
*> portable: unverified
*>---
*> POINTER [ TO type-name-1 ]; 8.3.2.2.30: "A type-name identifies a
*> type declaration specified by a data description entry." REC
*> is a record.
identification division. program-id. PTRNTR.
data division. working-storage section.
01 rec pic x value "r".
01 p2t typedef usage pointer to rec.
01 w type p2t.
procedure division.
p1. if w = null display "SHOULD NOT COMPILE". stop run.
