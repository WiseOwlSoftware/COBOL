*>--- conformance-case
*> id: pb8015_when_parenthesis_separators
*> rules: [FMT-7.3.13.2, SR-8.3.5-4, SR-8.3.5-8, SR-8.3.5-9, 2002-FMT-7.2.10.1, 2014-FMT-7.3.10.1,
*>    2002-SR-8.3.2-4, 2014-SR-8.3.2-4]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.3.5 SR4: "the COBOL characters right parenthesis and left parenthesis are separators"; SR8 and SR9 make
*> the space beside one optional (§2014:8.3.2 SR4, SR8, SR9 and §2002:8.3.2 SR4, SR8, SR9 the same). So (1)thru(2)
*> and 3 through(5) are the ranges of §2023:7.3.13.2 (§2014:7.3.10.1, §2002:7.2.10.1), 3 is in the second alone, and
*> "HIGH" is compiled.
identification division.
program-id. PB8015B.
procedure division.
>>evaluate 3
>>when (1)thru(2)
display "LOW"
>>when 3 through(5)
display "HIGH"
>>when other
display "OTHER"
>>end-evaluate
stop run.
