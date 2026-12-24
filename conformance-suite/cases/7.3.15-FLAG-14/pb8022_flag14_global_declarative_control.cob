*>--- conformance-case
*> id: pb8022_flag14_global_declarative_control
*> rules: [GR-7.3.15.4-5]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not specified, the
*> default for all options is off." The control of
*> pb8022_flag14_global_declarative: the same program without the
*> directive. That test fails when the marked line is flagged here too.
*> Fails if the program is not accepted or prints another line.
identification division.
program-id. PB8022BC.
environment division.
input-output section.
file-control.
  select q assign to "PB8022BC.dat" organization sequential.
data division.
file section.
fd q global. 01 qr pic x(8).
procedure division.
declaratives.
d1 section. use global after error procedure on input.
d1p. display "DECLARATIVE".
end declaratives.
main section.
m1.
  open output q
  close q
  open input q
  call "PB8022CC"
  stop run.
identification division.
program-id. PB8022CC.
procedure division.
  read q *> <<
  goback.
end program PB8022CC.
end program PB8022BC.
