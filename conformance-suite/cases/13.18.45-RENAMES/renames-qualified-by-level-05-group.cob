*>--- conformance-case
*> id: renames-qualified-by-level-05-group
*> rules: [SR-13.18.45.3-3, 2002-SR-13.16.43.2-3, 2014-SR-13.18.45.2-3]
*> source-format: free
*> portable: unverified
*>---
*> SR3: "Data-name-1 shall not be used as a qualifier. Data-name-1 may
*> be qualified only by the names of the associated level 01, FD, or SD
*> entries." G is a level 05 entry.
identification division. program-id. RENQGR.
data division. working-storage section.
01 r. 05 g. 10 a pic x(2). 10 b pic x(2).
66 x renames a thru b.
procedure division.
p1. display x of g.
 stop run.
