*>--- conformance-case
*> id: validate_ignores_index_pointer_object_items
*> rules: [GR-13.18.60.4-3, 2002-GR-13.16.58.3-3, 2014-GR-13.18.60.3-3]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*> portable: unverified
*>---
*> GR3: "A data item with usage index, message-tag, object reference,
*> pointer, function-pointer, or program-pointer is ignored by the
*> VALIDATE statement": the groups are valid while the other items are,
*> and only the numeric item's content makes them invalid. An
*> indicator for another operand is unchanged (13.18.62.4 GR6).
identification division. program-id. VALIGN.
data division. working-storage section.
01 t typedef strong. 05 tp1 pointer. 05 tx pic 9. 05 o object reference.
 05 pp program-pointer.
01 v type t.
01 q. 05 ix index. 05 q2 pic 9.
01 qr redefines q. 05 filler index. 05 q2x pic x.
01 m. 05 m1 pic x validate-status "E" error for tx
 validate-status "g" no error for tx.
 05 m2 pic x validate-status "E" error for q2.
 05 m3 pic x validate-status "E" error for q
 validate-status "g" no error for q.
procedure division.
p1. move 1 to tx. move 5 to q2. move "***" to m.
 validate v. display "[" m "]". validate q. display "[" m "]".
 move "x" to q2x. validate q. display "[" m "]". stop run.
