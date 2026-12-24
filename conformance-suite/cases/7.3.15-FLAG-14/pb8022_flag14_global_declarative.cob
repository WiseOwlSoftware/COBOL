*>--- conformance-case
*> id: pb8022_flag14_global_declarative
*> rules: [GR-7.3.15.4-4]
*> accept: {from: 2023}
*> flag: {kind: directive, at: {from: 2023}}
*> control: pb8022_flag14_global_declarative_control
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 d flags a READ without its AT END phrase "when a declarative that specifies INPUT or I-O is
*> specified". For a statement of a contained program §2023:14.9.49.4 GR4 selects the declarative its container
*> writes with the GLOBAL phrase, so the READ of PB8022C is flagged (COBOL1621), and the declarative runs for it.
*> The marked line is flagged. The control,
*> pb8022_flag14_global_declarative_control, is the same program
*> without the directive: its marked line draws no flag. Fails if the
*> compiler reports no diagnostic at the marked line that it does not
*> report for the control.
identification division.
program-id. PB8022B.
environment division.
input-output section.
file-control.
  select q assign to "pb8022b.dat" organization sequential.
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
  call "PB8022C"
  stop run.
identification division.
program-id. PB8022C.
procedure division.
>>flag-14 i-o-declarative on
  read q *> <<
  goback.
end program PB8022C.
end program PB8022B.
