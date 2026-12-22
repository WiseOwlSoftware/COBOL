*>--- conformance-case
*> id: SR-6_4_2-3-quotation-pair-control
*> rules: [SR-6.4.2-p3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:6.4.2 p3. Control of SR-6_4_2-3-quotation-pair: the doubled
*> quotation symbol stands on one line; displays AB"CD.
       >>SOURCE FORMAT IS FREE
identification division.
program-id. SR6423QC.
data division.
working-storage section.
01 w pic x(10).
procedure division.
move "AB"""-
"CD" to w.
display w.
stop run.
