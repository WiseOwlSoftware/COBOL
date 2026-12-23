*>--- conformance-case
*> id: GR-12_4_5_10_3-6
*> rules: [GR-12.4.5.10.3-6, GR-12.4.5.10.3-3]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.10.3 GR6: no ORGANIZATION clause implies RECORD SEQUENTIAL. A LINE SEQUENTIAL default would end the first
*> record at X"0A" (or refuse it). GR3: the length is not taken from a delimiter in the data.
identification division.
program-id. FXC22.
environment division.
input-output section.
file-control.
    select f assign "gr10306.dat" file status s.
    select g assign "gr10306.dat" organization is record sequential file status s.
data division.
file section.
fd f.
01 r pic x(4).
fd g.
01 gr pic x(4).
working-storage section.
01 s pic xx.
procedure division.
    open output f
    move x"410A4220" to r
    write r
    display "write " s
    move "Z" to r
    write r
    close f
    open input f
    read f
    if r = x"410A4220" display "omitted " s " same" else display "omitted " s " differs" end-if
    read f
    display "omitted " s " [" r "]"
    read f at end display "omitted " s " end" end-read
    close f
    open input g
    read g
    if gr = x"410A4220" display "written " s " same" else display "written " s " differs" end-if
    read g
    display "written " s " [" gr "]"
    read g at end display "written " s " end" end-read
    close g
    stop run.
