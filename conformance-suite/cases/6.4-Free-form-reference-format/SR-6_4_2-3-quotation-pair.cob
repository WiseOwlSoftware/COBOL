*>--- conformance-case
*> id: SR-6_4_2-3-quotation-pair
*> rules: [SR-6.4.2-p3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: SR-6_4_2-3-quotation-pair-control
*> source-format: free
*> portable: unverified
*>---
*> §2023:6.4.2 p3 "A pair of quotation symbols indicating a single
*> quotation symbol within a literal shall be specified on the same
*> line." The pair is split over two lines. The mark that a line of
*> a refused test needs would be text after the continuation
*> indicator, which is wrong by another rule, so the test is not in
*> the portable suite.
       >>SOURCE FORMAT IS FREE
identification division.
program-id. SR6423Q.
data division.
working-storage section.
01 w pic x(10).
procedure division.
move "AB""- *> <<
"""CD" to w.
display w.
stop run.
