*>--- conformance-case
*> id: qualified_record_key_name
*> rules: [FMT-8.4.2.2.2, 2002-FMT-8.4.1.1.1, 2014-FMT-8.4.1.1.1, GR-8.3.2.2-p2,
*>    2014-GR-8.1.2.1-3, GR-8.1.3.2-3]
*> accept: {from: 2002}
*> requires: [A.3-40]
*> source-format: free
*>---
*> The qualified record-key-name of §2023:8.4.2.2.2 format 6 (§2014:8.4.1.1.1, §2002:8.4.1.1.1): record-key-name-1
*> IN or OF file-name-1. Both files name their key RK, so each reference is unique through its file-name alone. The key
*> of F1 is B then A, that of F2 is D then C (§2023:12.4.5.12.4 GR2). READ F1 finds the record whose B and A are Y and 1,
*> F1Y1; START F2 stands at the record whose D and C are X and 2, F2X2, which READ NEXT gives.
identification division.
program-id. QRECKEY.
environment division.
input-output section.
file-control.
    select f1 assign to "qreckey1.dat" organization indexed access mode dynamic
        record key is rk source is b a file status is fs.
    select f2 assign to "qreckey2.dat" organization indexed access mode dynamic
        record key is rk source is d c file status is fs.
data division.
file section.
fd f1.
01 r1.
   05 a pic x.
   05 n1 pic x(4).
   05 b pic x.
fd f2.
01 r2.
   05 c pic x.
   05 n2 pic x(4).
   05 d pic x.
working-storage section.
01 fs pic xx.
procedure division.
main-p.
    open output f1 f2
    move "1F1X1X" to r1 write r1 end-write
    move "1F1Y1Y" to r1 write r1 end-write
    move "1F2X1X" to r2 write r2 end-write
    move "2F2X2X" to r2 write r2 end-write
    close f1 f2
    open input f1 f2
    move "Y" to b move "1" to a
    read f1 key is rk of f1 invalid key display "NO F1" end-read
    display n1
    move "X" to d move "2" to c
    start f2 key is = rk in f2 invalid key display "NO F2" end-start
    read f2 next at end display "END" end-read
    display n2
    close f1 f2
    stop run.
