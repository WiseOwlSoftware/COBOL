*>--- conformance-case
*> id: write_unsuccessful_record_area
*> rules: [GR-14.9.51.4-15, GR-14.9.51.4-1]
*> accept: {from: 2023}
*> requires: [A.4.12]
*> source-format: free
*>---
      *> §2023:14.9.51.4 GR15: "If the execution of a WRITE statement is unsuccessful, the write operation does not take place, the
      *> content of the record area is unaffected, and the I-O status of the write file connector is set to a value indicating
      *> the cause of the condition". Each leg shows the status, then the record area; the reads at the end show the files.
      *>   INDEXED    48 (open INPUT), 22 (key exists: the file keeps aOLD)
      *>   RELATIVE   sequential access, RELATIVE KEY PIC 9: record 10 does not fit it => 24 (GR29 a)), the key keeps 9
      *>   SEQUENTIAL RECORD VARYING 2 TO 4 DEPENDING ON L: L = 5 and L = 1 => 44 (GR14), L unchanged
      *> A file that is not open is not written to: the content of its record area is undefined (§2023:9.1.2).
      *> The USE procedure resumes after the WRITE, so that the run unit goes on after the statuses 44 and 48, which are fatal.
      *> A run-time that clears the record area after a failed WRITE changes the texts that follow the statuses; one that writes
      *> the record in spite of the status changes what the files hold.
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
01 n-x pic x(2).
01 gk-x pic x.
01 l-x pic x.
procedure division.
declaratives.
err section.
    use after standard exception procedure on f h.
err-p.
    display "USE procedure"
    resume at next statement.
end declaratives.
main section.
main-p.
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
    move gk to gk-x
    display "tenth " gs " " gr " " gk-x
    close g
    open input g
    perform until gs not = "00"
        read g at end continue not at end add 1 to n end-read
    end-perform
    close g
    move n to n-x
    display "records " n-x
    open output h
    write hr from "good"
    move 5 to l
    write hr from "long"
    move l to l-x
    display "over " hs " " hr " " l-x
    move 1 to l
    write hr from "tiny"
    move l to l-x
    display "under " hs " " hr " " l-x
    close h
    open input h
    read h end-read
    move l to l-x
    display "file has " hr " " l-x
    read h at end display "end" end-read
    close h
    goback.
end program wrunsuc.
