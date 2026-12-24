*>--- conformance-case
*> id: pb8024_flag14_value_editing_in_the_report_section_control
*> rules: [GR-7.3.15.4-5]
*> accept: {from: 2023}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*>---
*> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not specified, the
*> default for all options is off." The control of
*> pb8024_flag14_value_editing_in_the_report_section: the same program
*> without the directive. That test fails when the marked line is
*> flagged here too. Fails if the program is not accepted or prints
*> another line.
identification division.
program-id. PB8024A2C.
environment division.
input-output section.
file-control.
  select prf assign to "PB8024A2C.txt" organization line sequential.
  select inf assign to "PB8024A2C.txt" organization line sequential.
data division.
file section.
fd prf report is rp.
fd inf. 01 ir pic x(12).
working-storage section.
01 e pic x value "N".
report section.
rd rp page limit 20 lines.
01 det1 type is detail line plus 1.
  02 column 1 pic zz9 value zero.
  02 column 10 pic zz9 value 7. *> <<
procedure division.
open output prf
initiate rp
generate det1
terminate rp
close prf
open input inf
perform until e = "Y"
  read inf at end move "Y" to e
    not at end if ir not = spaces display ir "]" end-if
  end-read
end-perform
close inf
stop run.
