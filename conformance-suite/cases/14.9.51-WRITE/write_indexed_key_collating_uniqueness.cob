*>--- conformance-case
*> id: write_indexed_key_collating_uniqueness
*> rules: [GR-14.9.51.4-35, GR-12.4.5.6.4-4, GR-14.9.51.4-42, FMT-12.4.5.1,
*>    FMT-12.4.5.7.2, FMT-12.4.5.6.2]
*> accept: {from: 2023}
*> requires: [A.3-34, A.3-41]
*> source-format: free
*>---
      *> §2023:14.9.51.4 GR35: "The comparison used for ensuring uniqueness, for ordering records, or for suppressing records in the
      *> physical file is based on the collating sequence for the file according to the rules for a relation condition."
      *> The alphabet makes "a" = "A" < "b" = "B" < "c" = "C" = "?". So: "A" after "a" is 22 (prime key), "C" beside "c" 22 (no
      *> DUPLICATES), "A" beside "a" 02 (DUPLICATES); reading runs a, b, c, d; an alternate key "B" is suppressed by WHEN "b"
      *> (two such records are no duplicates, and a read by "B" is 23); in sequential access "a" after "B" is 21,
      *> though the native order has it higher. A key equal to the last one, "b" after "B", is both not greater (21, GR42a) and
      *> already present (22, GR42b); §2023:9.1.13.1 leaves the choice to the implementor, so one line stands for both.
      *> Each line shows the expected value beside the observed one.
identification division. program-id. wrcoll.
environment division. configuration section. special-names. alphabet ci is "a" also "A" "b" also "B" "c" also "C" also "?".
input-output section. file-control. 
select f assign "wrcoll1.dat" organization indexed access dynamic record rk collating sequence ci
 alternate record ra suppress when "b" alternate record rq with duplicates file status fs.
select g assign "wrcoll2.dat" organization indexed access sequential record gk collating sequence ci file status gs.
data division. file section. 
fd f. 01 r. 02 rk pic x. 02 ra pic x. 02 rq pic x.
fd g. 01 gr. 02 gk pic x.
working-storage section. 01 fs pic xx. 01 gs pic xx.
procedure division.
declaratives.
a1 section. use exception procedure on f g. a1p. continue.
end declaratives.
m section. m1.
open output f. move "aca" to r write r display "00 " fs. move "Axx" to r write r display "22 " fs. move "bCx" to r write r display "22 " fs. move "bBA" to r write r display "02 " fs.
 move "cbC" to r write r display "00 " fs. move "?zz" to r write r display "22 " fs.
move "da?" to r write r display "02 " fs. close f. open input f. 
perform until fs = "10" read f next at end continue not at end display r " " no advancing end-read end-perform. display "| aca bBA cbC da?".
move "?" to rq start f key = rq display "00 " fs. read f next display r fs " cbC02". read f next display r fs " da?00".
move "B" to ra read f key ra display "23 " fs. move "?" to ra read f key ra display r " aca". close f.
open output g. move "B" to gk write gr display "00 " gs. move "a" to gk write gr display "21 " gs.
 move "b" to gk write gr perform either. move "C" to gk write gr display "00 " gs. close g.
open extend g. move "a" to gk write gr display "21 " gs. move "c" to gk write gr perform either. move "z" to gk write gr display "00 " gs. close g. goback.
either. if gs = "21" or "22" display "21 OR 22" else display "OTHER " gs end-if.
