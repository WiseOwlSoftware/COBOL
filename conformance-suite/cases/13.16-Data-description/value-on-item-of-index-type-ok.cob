*>--- conformance-case
*> id: value-on-item-of-index-type-ok
*> rules: [SR-13.16.3-10, 2002-SR-13.14.2-10, 2014-SR-13.16.2-10]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of value-on-item-of-index-type: the entry of V has no
*> VALUE clause.
identification division. program-id. VALTYP.
data division. working-storage section.
01 ti typedef usage index.
01 v type ti.
procedure division.
p1. display "OK". stop run.
