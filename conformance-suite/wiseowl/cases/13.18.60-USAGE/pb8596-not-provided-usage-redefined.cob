*>--- conformance-case
*> id: pb8596-not-provided-usage-redefined
*> rules: [GR-13.18.60.4-17, DOC-A.3-19, 2014-DOC-A.3-15]
*> source-format: free
*> portable: unverified
*>---
*> A usage WiseOwl does not provide, described for items whose storage is
*> shared: redefined, EXTERNAL and BASED (2023 A.3 item 19; 2014 A.3 item 15).
*> Each entry is refused with COBOL1564, and that is the only message: the
*> statements that name the items and their groups are legal for a numeric item.
identification division.
program-id. pb8596a.
data division.
working-storage section.
01 g.
   03 x usage float-decimal-16.
01 r redefines g pic x.
01 e external.
   03 xe usage float-decimal-34.
01 b based.
   03 xb usage float-binary-128.
01 n pic 9(4).
procedure division.
    move 1 to x xe xb.
    add 1 to x.
    if x > 1 display x end-if.
    if x is numeric display "numeric" end-if.
    compute n = x + xe + xb.
    move spaces to g.
    display r.
    stop run.
