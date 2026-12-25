*>--- conformance-case
*> id: GR-12_4_5_6_4-6
*> rules: [GR-12.4.5.6.4-6, GR-12.4.5.6.4-2, SR-12.4.5.6.3-7]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-35, A.3-40]
*> source-format: free
*>---
*> §2023:12.4.5.6.4 GR6 for record-key-name-1: the value compared is the concatenation of GR2, never one component.
*> BK is P2 then P1. Record 1 has P2 = "AB", P1 = spaces: BK = "AB  ", suppressed. Record 2 has P1 = "AB", P2 = spaces:
*> BK = "  AB", kept. Record 3 has P2 = "AB", P1 = "CD": kept. AK is P1 P2, SUPPRESS SPACES: record 4 alone is suppressed.
identification division.
program-id. FXC23.
environment division.
configuration section.
special-names.
    alphabet std1 is standard-1.
input-output section.
file-control.
    select f assign "FXC23" indexed access dynamic record k
        alternate record bk source p2 p1 suppress when "AB"
        alternate record ak source p1 p2 suppress when spaces
        collating sequence std1
        file status is s.
data division.
file section.
fd f.
01 r.
   02 k pic x.
   02 p1 pic x(2).
   02 filler pic x.
   02 p2 pic x(2).
working-storage section.
01 s pic xx.
01 e pic 9.
procedure division.
m.
    open output f
    move "1" to k move spaces to p1 move "AB" to p2 write r display "write " s
    move "2" to k move "AB" to p1 move spaces to p2 write r display "write " s
    move "3" to k move "CD" to p1 move "AB" to p2 write r display "write " s
    move "4" to k move spaces to p1 p2 write r display "write " s
    close f
    open input f
    move low-values to p1 p2
    start f key >= bk
    display "BK:" no advancing perform walk
    move low-values to p1 p2
    start f key >= ak
    display "AK:" no advancing perform walk
    move spaces to p1 move "AB" to p2
    read f key is bk invalid key display "suppressed " s end-read
    close f
    stop run.
walk.
    move 0 to e
    perform until e = 1
        read f next at end move 1 to e not at end display " " k no advancing end-read
    end-perform
    display " .".

