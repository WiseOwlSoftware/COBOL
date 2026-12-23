*>--- conformance-case
*> id: FMT-12_4_5_13_2
*> rules: [FMT-12.4.5.13.2]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.13.2 prints RELATIVE KEY IS data-name-1 with KEY and IS not underlined, and the ORGANIZATION clause may be
*> the bare word RELATIVE: the two clauses side by side, in both orders, with the optional words present and absent.
identification division.
program-id. FXC21.
environment division.
input-output section.
file-control.
    select a assign "FXC21" relative relative k1 access dynamic.
    select b assign "FXC21" relative k2 relative access dynamic.
    select c assign "FXC21" relative is k3 organization relative access dynamic.
    select d assign "FXC21" access dynamic relative key k4 relative.
data division.
file section.
fd a.
01 ra pic x(4).
fd b.
01 rb pic x(4).
fd c.
01 rc pic x(4).
fd d.
01 rd-1 pic x(4).
working-storage section.
01 k1 pic 99.
01 k2 pic 99.
01 k3 pic 99.
01 k4 pic 99.
procedure division.
    open output a
    move 7 to k1 move "sevn" to ra write ra
    move 3 to k1 move "thre" to ra write ra
    close a
    open input b c d
    move 7 to k2 read b display rb " " k2
    move 3 to k3 read c display rc " " k3
    read d next display rd-1 " " k4
    read d next display rd-1 " " k4
    close b c d
    stop run.

