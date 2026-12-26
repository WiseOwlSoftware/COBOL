*>--- conformance-case
*> id: pb8022_flag14_declarative_not_invalid_key
*> rules: [GR-7.3.15.4-4, GR-7.3.15.4-2]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-36]
*> flag: {kind: directive, at: {from: 2023}}
*> control: pb8022_flag14_declarative_not_invalid_key_control
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 d: an input-output statement that can be specified with an INVALID KEY phrase and "is specified
*> without that phrase", and a READ without its AT END phrase, are flagged when a declarative for the open mode is
*> specified. NOT INVALID KEY and NOT AT END are other phrases, so each READ is without the phrase, and the
*> declarative runs for it (§2023:9.1.14). WiseOwl's warning is COBOL1621.
*> Fails if a READ with NOT AT END or NOT INVALID KEY is not flagged, or the declarative does not run for the at
*> end condition and the invalid key condition of the empty file.
*> The marked line is flagged. The control,
*> pb8022_flag14_declarative_not_invalid_key_control, is the same
*> program without the directive: its marked line draws no flag. Fails
*> if the compiler reports no diagnostic at the marked line that it
*> does not report for the control.
identification division.
program-id. PB8022A2.
environment division.
input-output section.
file-control.
  select k assign to "PB8022A2.dat" organization indexed access dynamic record key kk.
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
>>flag-14 i-o-declarative on
  read k next not at end display "FOUND" end-read
  move "zzzz" to kk
  read k not invalid key display "FOUND" end-read *> <<
  stop run.
