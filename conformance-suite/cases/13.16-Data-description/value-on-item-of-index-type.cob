*>--- conformance-case
*> id: value-on-item-of-index-type
*> rules: [SR-13.16.3-10, 2002-SR-13.14.2-10, 2014-SR-13.16.2-10]
*> source-format: free
*> portable: unverified
*>---
*> SR10: "The VALUE clause shall not be specified for data items of
*> class index, message-tag, object, or pointer." V is of class index
*> by its type (13.18.57.4 GR1), and its entry has a VALUE clause.
identification division. program-id. VALTYP.
data division. working-storage section.
01 ti typedef usage index.
01 v type ti value 1.
procedure division.
p1. display "SHOULD NOT COMPILE". stop run.
