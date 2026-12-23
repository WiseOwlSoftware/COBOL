*>--- conformance-case
*> id: validate_status_stage_order
*> rules: [FMT-13.18.62.2, 2002-FMT-13.16.60.1, 2014-FMT-13.18.62.1]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*> portable: unverified
*>---
*> ON { |FORMAT |CONTENT |RELATION| }: one or more, once each, in any
*> order (5.2.6.4); FOR { identifier-2 } ... ; VAL-STATUS, IS and WHEN
*> optional. A is not numeric: a format error. B is valid.
identification division. program-id. VSORDR.
data division. working-storage section.
01 r. 05 a pic 99. 05 b pic x.
01 rx redefines r pic x(3).
01 m.
 05 m1 pic x val-status "1" error on content format for a.
 05 m2 pic x validate-status is "2" when error on relation content format for a.
 05 m3 pic x val-status is "3" error on relation content for a.
 05 m4 pic x val-status "4" when no error on relation format for a.
 05 m5 pic x val-status "5" error on format for b a.
 05 m6 pic x val-status "6" no error on relation for a.
procedure division.
p1. move "1xb" to rx. move all "*" to m. validate r. display "[" m "]".
 move "12b" to rx. move all "*" to m. validate r. display "[" m "]".
 stop run.
