*>--- conformance-case
*> id: pb8024_flag14_value_editing_in_the_report_section
*> rules: [GR-7.3.15.4-4, SR-13.18.63.3-6]
*> accept: {from: 2023}
*> requires: [A.1-159, A.4.11]
*> flag: {kind: directive, at: {from: 2023}}
*> control: pb8024_flag14_value_editing_in_the_report_section_control
*> source-format: free
*>---
*> §2023:7.3.15.4 GR4 g, l and j flag the figurative constant ZERO and a literal without editing symbols in the VALUE
*> clause of a numeric-edited data item, and §2023:13.18.63.3 SR6 gives "literals in formats 1, 2, and 4 of the VALUE
*> clause", format 4 being the report section's, the one numeric-edited rule. Both report items are flagged
*> (COBOL1621), and print 0 and 7 as edited by ZZ9.
*> The marked line is flagged. The control,
*> pb8024_flag14_value_editing_in_the_report_section_control, is the
*> same program without the directive: its marked line draws no flag.
*> Fails if the compiler reports no diagnostic at the marked line that
*> it does not report for the control.
identification division.
program-id. PB8024A2.
environment division.
input-output section.
file-control.
  select prf assign to "PB8024A2.txt" organization line sequential.
  select inf assign to "PB8024A2.txt" organization line sequential.
data division.
file section.
fd prf report is rp.
fd inf. 01 ir pic x(12).
working-storage section.
01 e pic x value "N".
>>flag-14 value-zero value-editing num-ed-zero-figconst on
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
