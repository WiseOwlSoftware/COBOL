*>--- conformance-case
*> id: write_from_literal_and_function
*> rules: [GR-14.9.51.4-5]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
      *> §2023:14.9.51.4 GR5: a WRITE of record-name-1 with FROM is equivalent to "MOVE identifier-1 TO record-name-1" or "MOVE
      *> literal-1 TO record-name-1", "according to the rules specified for the MOVE statement", and the same WRITE without
      *> FROM. SAME RECORD AREA keeps the record available (GR4), so each DISPLAY shows what the implicit MOVE stored.
      *>   X(6)     literal "ab" padded; "abcdefgh" truncated; ALL "xy" repeated; QUOTE repeated; UPPER-CASE("qr")
      *>   9(3)V99  -12.345 => 01234, the sign and the third decimal lost
      *>   ZZ9.99   the same item => " 12.34"; zero => "  0.00"
      *>   1(4)     B"11" => 1100 (left-justified, boolean zero fill)
      *>   N(3)     "cd" => N"cd "
identification division.
program-id. wrfromlf.
environment division.
input-output section.
file-control.
    select f assign to "wrfromlf1.dat" organization sequential file status fs.
    select g assign to "wrfromlf2.dat" organization sequential file status fs.
i-o-control.
    same record area for f g.
data division.
file section.
fd f.
01 fx pic x(6).
01 f9 pic 9(3)v99.
01 fe pic zz9.99.
01 fb pic 1(4).
01 fn pic n(3).
fd g.
01 gx pic x(6).
working-storage section.
01 fs pic xx.
01 s pic s9(3)v9(3) value -12.345.
01 q pic xx value "qr".
procedure division.
main-p.
    open output f
    write fx from "ab"
    display "[" fx "] " fs
    write fx from "abcdefgh"
    display "[" fx "] " fs
    write fx from all "xy"
    display "[" fx "] " fs
    write fx from quote
    display "[" fx "] " fs
    write fx from function upper-case(q)
    display "[" fx "] " fs
    write f9 from s
    display "[" fx(1:5) "] " fs
    write fe from s
    display "[" fe "] " fs
    write fe from zero
    display "[" fe "] " fs
    write fb from b"11"
    display "[" fb "] " fs
    write fn from "cd"
    display "[" fn "] " fs
    close f
    goback.
end program wrfromlf.
