*>--- conformance-case
*> id: leap_second_bare_is_on
*> rules: [FMT-7.3.17.2, 2014-FMT-7.3.15.1]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.17.2 (§2014:7.3.15.1) underlines OFF and not ON, so the bare directive is complete and implies ON, here
*> after an OFF. With ON a seconds subfield of 60 is admitted, and 23:59:60 is 86400 seconds past midnight; with OFF
*> it is an invalid argument.
>>leap-second off
>>leap-second
identification division.
program-id. LEAPBARE.
data division.
working-storage section.
01 n pic 9(5).
01 e pic x(5).
procedure division.
compute n = function seconds-from-formatted-time("hh:mm:ss" "23:59:60")
move n to e
display e
stop run.
