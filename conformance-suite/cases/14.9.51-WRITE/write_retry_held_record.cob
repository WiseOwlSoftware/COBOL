*>--- conformance-case
*> id: write_retry_held_record
*> rules: [GR-14.9.51.4-16]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-31, A.3-32, A.4.3, A.4.7]
*> source-format: free
*> portable: unverified
*>---
      *> §2023:14.9.51.4 GR16: the RETRY phrase controls a WRITE "where resources needed to write a record are locked", and "The
      *> I-O status is set in accordance with the rules in 14.7.9". The resource here is the identity of a record another
      *> file connector DELETEd under commit control: it stays held until the COMMIT (A.1 item 152, under §2023:9.1.16's "The
      *> implementor may specify circumstances other than a locked logical record").
      *>   WRITE with no RETRY, RETRY 0 TIMES, RETRY 2 TIMES, RETRY FOR 1 SECONDS => 51 (§2023:14.7.9.3 GR4a and its last
      *>   paragraph); neither INVALID KEY nor NOT INVALID KEY runs, 51 being no invalid key condition and no success.
      *>   RETRY FOREVER against a holder of this run unit => 52 (A.1 item 109).
      *>   After the COMMIT the same WRITE => 00 and NOT INVALID KEY; again => 22 and INVALID KEY, RETRY or not (GR33 a)).
identification division.
program-id. wrrtheld.
environment division.
input-output section.
file-control.
    select f assign to "wrretry.dat" organization relative access dynamic
        relative key fk sharing with all other file status fs.
    select g assign to "wrretry.dat" organization relative access dynamic
        relative key gk lock mode manual with lock on multiple records file status gs.
i-o-control.
    apply commit f.
data division.
file section.
fd f.
01 fr pic x(4).
fd g.
01 gr pic x(4).
working-storage section.
01 fk pic 99 value 1.
01 gk pic 99 value 1.
01 fs pic xx.
01 gs pic xx.
procedure division.
main-p.
    open output g
    write gr from "old"
    close g
    open i-o f
    open i-o sharing with all other g
    delete f record
    display "delete " fs
    write gr from "new" invalid key display "IK" not invalid key display "NIK" end-write
    display "none " gs
    write gr from "new" retry 0 times invalid key display "IK" not invalid key display "NIK" end-write
    display "0 times " gs
    write gr from "new" retry 2 times invalid key display "IK" not invalid key display "NIK" end-write
    display "2 times " gs
    write gr from "new" retry for 1 seconds invalid key display "IK" not invalid key display "NIK" end-write
    display "seconds " gs
    write gr from "new" retry forever invalid key display "IK" not invalid key display "NIK" end-write
    display "forever " gs
    commit
    write gr from "new" retry 2 times invalid key display "IK" not invalid key display "NIK" end-write
    display "free " gs
    write gr from "dup" retry forever invalid key display "IK" not invalid key display "NIK" end-write
    display "exists " gs
    move spaces to gr
    read g with no lock end-read
    display gr
    close f g
    goback.
end program wrrtheld.
