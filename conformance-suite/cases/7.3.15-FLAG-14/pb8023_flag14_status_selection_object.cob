*>--- conformance-case
*> id: pb8023_flag14_status_selection_object
*> rules: [GR-7.3.15.4-4]
*> accept: {from: 2023}
*> flag: {kind: directive, at: {from: 2023}}
*> control: pb8023_flag14_status_selection_object_control
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 e: "A reference to a data item specified in a
*> FILE STATUS clause that tests for '04' shall be flagged." A pair of
*> an EVALUATE statement is one relation whichever side the item is on
*> (§2023:14.9.13.4 GR4).
*> The marked line is flagged. The control,
*> pb8023_flag14_status_selection_object_control, is the same program
*> without the directive: its marked line draws no flag. Fails if the
*> compiler reports no diagnostic at the marked line that it does not
*> report for the control.
identification division.
program-id. PB8023AD.
environment division.
input-output section.
file-control.
  select q assign to "PB8023AD.dat" organization sequential file status fs.
data division.
file section.
fd q. 01 qr pic x(8).
working-storage section.
01 fs pic xx value "04".
   88 mismatch value "04".
01 length-mismatch constant as "04".
procedure division.
>>flag-14 i-o-status-04 on
  evaluate "04" when fs display "reversed" end-evaluate *> <<
  stop run.
