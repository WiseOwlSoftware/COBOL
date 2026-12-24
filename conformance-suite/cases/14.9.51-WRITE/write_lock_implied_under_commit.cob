*>--- conformance-case
*> id: write_lock_implied_under_commit
*> rules: [GR-14.9.51.4-11]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.4.3, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> Each file has one record in a block: a record can be locked
*> because it is in the block of a locked one (§2023:9.1.16, NOTE).
      *> §2023:14.9.51.4 GR11: "If record locks have an effect for the write file connector and the WITH LOCK phrase is specified
      *> or implied, the record lock associated with the record written is set when the execution of the WRITE statement is
      *> successful." The IMPLIED arm: §2023:9.1.16 applies "an implicit LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS" to
      *> a file subject to commit and rollback, and "A COMMIT statement releases all record locks" of such files.
      *> F is subject to commit; G is another file connector on the same physical file, manual multiple record locking.
      *>   IMPLIED   F writes 5 with no phrase (it may write none, §2023:14.9.51.3 SR22) => G reads 5: 51; after COMMIT: 00
      *>   SPECIFIED G writes 6 WITH LOCK => a third connector H reads 6: 51; G writes 7 without the phrase => H reads 7: 00
      *>   UNLOCK of G releases 6 (§2023:14.9.47.4 GR1) => H reads 6: 00
identification division.
program-id. wrlkimp.
environment division.
input-output section.
file-control.
    select f assign to "wrlkimp.dat" organization relative access dynamic
        relative key fk sharing with all other file status fs.
    select g assign to "wrlkimp.dat" organization relative access dynamic
        relative key gk lock mode manual with lock on multiple records file status gs.
    select h assign to "wrlkimp.dat" organization relative access dynamic
        relative key hk lock mode manual file status hs.
i-o-control.
    apply commit f.
data division.
file section.
fd f BLOCK CONTAINS 1 RECORDS.
01 fr pic x(4).
fd g BLOCK CONTAINS 1 RECORDS.
01 gr pic x(4).
fd h BLOCK CONTAINS 1 RECORDS.
01 hr pic x(4).
working-storage section.
01 fk pic 99.
01 gk pic 99.
01 hk pic 99.
01 hs pic xx.
01 fs pic xx.
01 gs pic xx.
procedure division.
main-p.
    open output g
    move 1 to gk
    write gr from "g1"
    close g
    open i-o f
    open i-o sharing with all other g
    move 5 to fk
    write fr from "f5"
    display "write f5 " fs
    move 5 to gk
    read g with no lock end-read
    display "g reads 5 " gs
    commit
    read g with no lock end-read
    display "after commit " gs
    move 6 to gk
    write gr from "g6" with lock
    display "write g6 " gs
    move 7 to gk
    write gr from "g7"
    display "write g7 " gs
    open input sharing with all other h
    move 6 to hk
    read h with no lock end-read
    display "h reads 6 " hs
    move 7 to hk
    read h with no lock end-read
    display "h reads 7 " hs
    unlock g
    move 6 to hk
    read h with no lock end-read
    display "after unlock " hs
    close f g h
    goback.
end program wrlkimp.
