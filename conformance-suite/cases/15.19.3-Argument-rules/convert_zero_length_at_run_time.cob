*>--- conformance-case
*> id: convert_zero_length_at_run_time
*> rules: [AR-15.19.3-1]
*> accept: {from: 2023}
*> requires: [A.4.5, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> §2023:15.19.3 AR1: "Argument-1 shall not be of zero length", asked at run time of a dynamic-length item of length 0;
*> §2023:15.3: EC-ARGUMENT-FUNCTION is set to exist.
>>turn ec-argument-function checking on
identification division.
program-id. rc25e.
data division.
working-storage section.
01 d pic x dynamic length.
procedure division.
declaratives.
d1 section. use after exception condition ec-argument-function.
d1p. display "raised " function exception-status resume at next statement.
end declaratives.
m section.
p1.
  display "[" function convert(d anum anum hex) "]".
  move "A" to d.
  display "[" function convert(d anum anum hex) "]".
  stop run.
