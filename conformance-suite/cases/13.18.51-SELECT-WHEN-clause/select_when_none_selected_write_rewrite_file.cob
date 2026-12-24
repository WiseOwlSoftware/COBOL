*>--- conformance-case
*> id: select_when_none_selected_write_rewrite_file
*> rules: [GR-13.18.51.4-4, 2014-GR-13.18.51.3-4]
*> accept: {from: 2014}
*> requires: [A.1-184-ebcdic, A.3-27, A.3-32, A.3-35, A.4.8, A.4.13]
*> source-format: free
*> portable: unverified
*>---
*> GR1: evaluated for WRITE and REWRITE with the FILE phrase when the
*> entry has a CODE-SET clause; GR4: no entry selected = unsuccessful,
*> I-O status 45. The refused WRITE and REWRITE change nothing: the
*> first record read is A012, then Bnew after the second REWRITE. The
*> record-name WRITE of D is not evaluated, its READ is: 45.
identification division. program-id. SELWRF.
environment division. configuration section.
special-names. alphabet eb is ebcdic.
input-output section. file-control.
 select f assign "SELWRF.dat" organization sequential file status st.
data division. file section. fd f code-set is eb.
01 fa select when is-a. 05 ka pic x. 88 is-a value "A". 05 na pic 9(3).
01 fb select when is-b. 05 kb pic x. 88 is-b value "B". 05 tb pic x(3).
working-storage section. 01 st pic xx. 01 w pic x(4) value "Czzz".
procedure division.
p1. open output f. write file f from w. display "write " st.
 move "A012" to w. write file f from w. display "write " st.
 move "Dqqq" to fb. write fb. display "write record " st. close f.
 open i-o f. read f. display "read " st " " fb.
 move "Dyyy" to w. rewrite file f from w. display "rewrite " st. close f.
 open i-o f. read f. display "read " st " " fb.
 move "Bnew" to w. rewrite file f from w. display "rewrite " st. close f.
 open input f. read f. display "read " st " " fb.
 read f. display "read " st. close f. stop run.
