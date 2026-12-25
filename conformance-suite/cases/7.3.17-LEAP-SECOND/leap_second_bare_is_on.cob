*>--- conformance-case
*> id: leap_second_bare_is_on
*> rules: [FMT-7.3.17.2, 2014-FMT-7.3.15.1, GR-7.3.17.4-4, 2014-GR-7.3.15.3-4, GR-7.3.17.4-6,
*>    2014-GR-7.3.15.3-6]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:7.3.17.2 (§2014:7.3.15.1) underlines OFF and not ON, so the bare directive is complete and implies ON, here
*> after an OFF. With ON a seconds subfield of 60 is admitted, and 23:59:60 is 86400 seconds past midnight; with OFF
*> it is an invalid argument. As a standard numeric time form value 86400 is "less than 86,401" (§2023:7.3.17.4 GR4,
*> §2014:7.3.15.3 GR4), so FORMATTED-TIME gives 235960 for it. 235960 is a valid time, its seconds "less than 61"
*> (GR6), and 235961 is not: its sixth character is wrong.
>>leap-second off
>>leap-second
identification division.
program-id. LEAPBARE.
data division.
working-storage section.
01 n pic 9(5).
01 e pic x(5).
01 f pic x(6).
procedure division.
compute n = function seconds-from-formatted-time("hh:mm:ss" "23:59:60")
move n to e
display e
move function formatted-time("hhmmss" 86400) to f
display f
if function test-formatted-datetime("hhmmss" "235960") = 0
    display "60 valid"
else
    display "60 not valid"
end-if
if function test-formatted-datetime("hhmmss" "235961") = 6
    display "61 not valid"
else
    display "61 valid"
end-if
stop run.
