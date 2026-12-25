*>--- conformance-case
*> id: write_unsuccessful_record_area
*> rules: [GR-14.9.51.4-15, GR-14.9.51.4-1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
      *> §2023:14.9.51.4 GR15: "If the execution of a WRITE statement is unsuccessful, the write operation does not take place, the
      *> content of the record area is unaffected, and the I-O status of the write file connector is set to a value indicating
      *> the cause of the condition". Each leg shows the status, then the record area (of an open file); the reads at the end show the files.
      *>   INDEXED    48 (not open; open INPUT), 22 (key exists: the file keeps aOLD)
      *>   RELATIVE   sequential access, RELATIVE KEY PIC 9: record 10 does not fit it => 24 (GR29 a)), the key keeps 9
      *>   SEQUENTIAL RECORD VARYING 2 TO 4 DEPENDING ON L: L = 5 and L = 1 => 44 (GR14), L unchanged
identification division.
program-id. wrunsuc.
environment division.
input-output section.
file-control.
    select f assign to "wrunsuc1.dat" organization indexed access dynamic
        record key fk file status fs.
    select g assign to "wrunsuc2.dat" organization relative access sequential
        relative key gk file status gs.
    select h assign to "wrunsuc3.dat" organization sequential file status hs.
data division.
file section.
fd f.
01 fr.
    02 fk pic x.
    02 fd1 pic x(3).
fd g.
01 gr pic x(3).
fd h record is varying in size from 2 to 4 characters depending on l.
01 hr pic x(4).
working-storage section.
01 fs pic xx.
01 gs pic xx.
01 hs pic xx.
01 gk pic 9 value 0.
01 l pic 9 value 4.
01 n pic 99 value 0.
procedure division.
main-p.
    write fr from "aNEW"
    display "closed " fs
    open output f
    write fr from "aOLD"
    display "first " fs
    write fr from "aNEW" invalid key display "IK " fr not invalid key display "NIK" end-write
    display "exists " fs " " fr
    close f
    open input f
    write fr from "bNO1" invalid key display "IK" not invalid key display "NIK" end-write
    display "input " fs " " fr
    move "a" to fk
    read f end-read
    display "file has " fr
    move "b" to fk
    read f invalid key display "no b" end-read
    close f
    open output g
    perform 9 times
        write gr from "yyy"
    end-perform
    write gr from "zzz" invalid key display "IK " gr not invalid key display "NIK" end-write
    display "tenth " gs " " gr " " gk
    close g
    open input g
    perform until gs not = "00"
        read g at end continue not at end add 1 to n end-read
    end-perform
    close g
    display "records " n
    open output h
    write hr from "good"
    move 5 to l
    write hr from "long"
    display "over " hs " " hr " " l
    move 1 to l
    write hr from "tiny"
    display "under " hs " " hr " " l
    close h
    open input h
    read h end-read
    display "file has " hr " " l
    read h at end display "end" end-read
    close h
    goback.
end program wrunsuc.
