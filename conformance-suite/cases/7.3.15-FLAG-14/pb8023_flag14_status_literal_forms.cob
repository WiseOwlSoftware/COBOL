*>--- conformance-case
*> id: pb8023_flag14_status_literal_forms
*> rules: [GR-7.3.15.4-4, GR-13.10.4-1]
*> accept: {from: 2023}
*> flag: {kind: directive, at: {from: 2023}}
*> control: pb8023_flag14_status_literal_forms_control
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 e: "A reference to a data item specified in a FILE STATUS clause that tests for '04' shall be
*> flagged." A constant-name is as if its literal were written (§2023:13.10.4 GR1), the integer literal 04 is
*> compared as its digits (§2023:8.8.4.2.5), a pair of an EVALUATE statement is one relation whichever side the item
*> is (§2023:14.9.13.4 GR4), and a condition-name of the item tests for its value as a selection subject too. Each is
*> true of FS = "04" and is flagged (COBOL1621); unit FlagPopulationTests counts them.
*> Fails if one of the four conditions is false; the warning is judged beside the output.
*> The marked line is flagged. The control,
*> pb8023_flag14_status_literal_forms_control, is the same program
*> without the directive: its marked line draws no flag. Fails if the
*> compiler reports no diagnostic at the marked line that it does not
*> report for the control.
identification division.
program-id. PB8023A.
environment division.
input-output section.
file-control.
  select q assign to "pb8023a.dat" organization sequential file status fs.
data division.
file section.
fd q. 01 qr pic x(8).
working-storage section.
01 fs pic xx value "04".
   88 mismatch value "04".
01 length-mismatch constant as "04".
procedure division.
>>flag-14 i-o-status-04 on
  if fs = length-mismatch display "constant" end-if *> <<
  if fs = 04 display "numeric" end-if
  evaluate "04" when fs display "reversed" end-evaluate
  evaluate mismatch when true display "subject" end-evaluate
  stop run.
