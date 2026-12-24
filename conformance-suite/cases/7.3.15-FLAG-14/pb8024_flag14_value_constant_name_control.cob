*>--- conformance-case
*> id: pb8024_flag14_value_constant_name_control
*> rules: [GR-7.3.15.4-5]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.15.4 GR5: "If the FLAG-14 directive is not specified, the
*> default for all options is off." The control of
*> pb8024_flag14_value_constant_name: the same program without the
*> directive. That test fails when the marked line is flagged here too.
*> Fails if the program is not accepted or prints another line.
identification division.
program-id. PB8024BC.
data division.
working-storage section.
01 five constant as 5.
01 w pic zz9 value five. *> <<
procedure division.
display w
stop run.
