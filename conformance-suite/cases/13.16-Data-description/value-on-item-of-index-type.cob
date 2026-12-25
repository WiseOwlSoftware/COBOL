*>--- conformance-case
*> id: value-on-item-of-index-type
*> rules: [SR-13.16.3-10, 2002-SR-13.14.2-10, 2014-SR-13.16.2-10]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: value-on-item-of-index-type-ok
*> source-format: free
*>---
*> §2023:13.16.3 SR10: "The VALUE clause shall not be specified for data
*> items of class index, message-tag, object, or pointer." (§2002:13.14.2
*> SR10 and §2014:13.16.2 SR10 the same for class index.) V is of class index
*> by its type (§2023:13.18.57.4 GR1), and its entry has a VALUE clause. A
*> compiler that looks for a USAGE clause in the entry itself accepts it.
identification division. program-id. VALTYP.
data division. working-storage section.
01 ti typedef usage index.
01 v type ti value 1.  *> <<
procedure division.
p1. display "OK". stop run.
