*>--- conformance-case
*> id: GR-12_4_5_9_4-6
*> rules: [GR-12.4.5.9.4-6]
*> accept: {from: 2023}
*> requires: [A.3-31, A.3-32, A.3-35, A.4.7]
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.4.5.9.4 GR6: "Execution of any I-O statement except START releases any previously locked record". A locks
*> record 1 before each statement; B (its own connector) then reads record 1: 51 = still locked, 00 = released.
*> Single locking: A omits the LOCK ON phrase.
identification division.
program-id. FXC24.
environment division.
input-output section.
file-control.
    select a assign "FXC24" relative relative ka access dynamic
        status sa sharing all lock automatic.
    select b assign "FXC24" relative relative kb access dynamic
        status sb sharing all lock manual.
data division.
file section.
fd a.
01 ra pic x(4).
fd b.
01 rb pic x(4).
working-storage section.
01 ka pic 99.
01 kb pic 99.
01 sa pic xx.
01 sb pic xx.
procedure division.
m.
    open output a
    perform varying ka from 1 by 1 until ka > 6
        move "rec" to ra write ra
    end-perform
    close a
    open i-o a b
    perform lock-1 display "locked " no advancing perform try-1
    move 3 to ka start a key = ka
    display "start " sa " " no advancing perform try-1
    move 9 to ka start a key = ka
    display "start " sa " " no advancing perform try-1
    move 9 to ka read a
    display "read " sa " " no advancing perform try-1
    perform lock-1 move 7 to ka write ra
    display "write " sa " " no advancing perform try-1
    perform lock-1 move 2 to ka rewrite ra
    display "rewrite " sa " " no advancing perform try-1
    perform lock-1 move 6 to ka delete a
    display "delete " sa " " no advancing perform try-1
    perform lock-1 move 6 to ka delete a
    display "delete " sa " " no advancing perform try-1
    perform lock-1 move 1 to ka write ra
    display "write " sa " " no advancing perform try-1
    perform lock-1 unlock a
    display "unlock " sa " " no advancing perform try-1
    close a b
    stop run.
lock-1.
    move 1 to ka read a.
try-1.
    move 1 to kb read b display sb.
