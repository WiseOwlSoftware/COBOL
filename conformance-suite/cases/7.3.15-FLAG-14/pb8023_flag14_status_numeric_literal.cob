*>--- conformance-case
*> id: pb8023_flag14_status_numeric_literal
*> rules: [GR-7.3.15.4-4]
*> accept: {from: 2023}
*> flag: {kind: directive, at: {from: 2023}}
*> control: pb8023_flag14_status_numeric_literal_control
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 e: "A reference to a data item specified in a
*> FILE STATUS clause that tests for '04' shall be flagged." The item
*> is compared with the integer literal 04, which is compared as its
*> digits (§2023:8.8.4.2.5).
*> The marked line is flagged. The control,
*> pb8023_flag14_status_numeric_literal_control, is the same program
*> without the directive: its marked line draws no flag. Fails if the
*> compiler reports no diagnostic at the marked line that it does not
*> report for the control.
identification division.
program-id. PB8023A2.
environment division.
input-output section.
file-control.
  select q assign to "PB8023A2.dat" organization sequential file status fs.
data division.
file section.
fd q. 01 qr pic x(8).
working-storage section.
01 fs pic xx value "04".
   88 mismatch value "04".
01 length-mismatch constant as "04".
procedure division.
>>flag-14 i-o-status-04 on
  if fs = 04 display "numeric" end-if *> <<
  stop run.
