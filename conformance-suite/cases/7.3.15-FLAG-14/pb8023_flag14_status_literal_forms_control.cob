*>--- conformance-case
*> id: pb8023_flag14_status_literal_forms_control
*> rules: [GR-7.3.15.4-5]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not specified, the
*> default for all options is off." The control of
*> pb8023_flag14_status_literal_forms: the same program without the
*> directive. That test fails when the marked line is flagged here too.
*> Fails if the program is not accepted or prints another line.
identification division.
program-id. PB8023AC.
environment division.
input-output section.
file-control.
  select q assign to "PB8023AC.dat" organization sequential file status fs.
data division.
file section.
fd q. 01 qr pic x(8).
working-storage section.
01 fs pic xx value "04".
   88 mismatch value "04".
01 length-mismatch constant as "04".
procedure division.
  if fs = length-mismatch display "constant" end-if *> <<
  if fs = 04 display "numeric" end-if
  evaluate "04" when fs display "reversed" end-evaluate
  evaluate mismatch when true display "subject" end-evaluate
  stop run.
