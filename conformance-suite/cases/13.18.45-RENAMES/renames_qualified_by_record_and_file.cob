*>--- conformance-case
*> id: renames_qualified_by_record_and_file
*> rules: [SR-13.18.45.3-3, 2002-SR-13.16.43.2-3, 2014-SR-13.18.45.2-3]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> SR3: data-name-1 may be qualified by the level 01 and the FD name.
identification division. program-id. RENQFD.
environment division. input-output section. file-control.
 select f assign "RENQFD.dat" organization sequential.
data division. file section. fd f.
01 r. 05 a pic x(2). 05 b pic x(2).
66 x renames a thru b.
working-storage section.
01 s. 05 a pic x(2). 05 b pic x(2).
66 x renames a thru b.
procedure division.
p1. open output f. move "ABCD" to x of f. move "zzzz" to x of s.
 display "[" x of r of f "][" x of r "][" x of f "][" x of s "]".
 write r. close f. stop run.
