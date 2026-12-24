*>--- conformance-case
*> id: pb8022_flag14_declarative_not_invalid_key_control
*> rules: [GR-7.3.15.4-5]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-36]
*> source-format: free
*>---
*> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not specified, the
*> default for all options is off." The control of
*> pb8022_flag14_declarative_not_invalid_key: the same program without
*> the directive. That test fails when the marked line is flagged here
*> too. Fails if the program is not accepted or prints another line.
identification division.
program-id. PB8022A2C.
environment division.
input-output section.
file-control.
  select k assign to "PB8022A2C.dat" organization indexed access dynamic record key kk.
data division.
file section.
fd k. 01 kr. 02 kk pic x(4). 02 kd pic x(4).
procedure division.
declaratives.
d1 section. use after error procedure on i-o.
d1p. display "DECLARATIVE".
end declaratives.
main section.
m1.
  open output k
  close k
  open i-o k
  read k next not at end display "FOUND" end-read
  move "zzzz" to kk
  read k not invalid key display "FOUND" end-read *> <<
  stop run.
