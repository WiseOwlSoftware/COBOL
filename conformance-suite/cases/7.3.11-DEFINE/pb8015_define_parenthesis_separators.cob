*>--- conformance-case
*> id: pb8015_define_parenthesis_separators
*> rules: [FMT-7.3.11.2, SR-8.3.5-4, SR-8.3.5-8, SR-8.3.5-9, 2002-FMT-7.2.9.1, 2014-FMT-7.3.9.1, 2002-SR-8.3.2-4,
*>    2014-SR-8.3.2-4]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.3.5 SR4: "the COBOL characters right parenthesis and left parenthesis are separators"; SR8 and SR9 make
*> the space beside one optional (§2014:8.3.2 SR4, SR8, SR9 and §2002:8.3.2 SR4, SR8, SR9 the same). So AS( and
*> )OVERRIDE write the words AS and OVERRIDE of §2023:7.3.11.2 (§2014:7.3.9.1, §2002:7.2.9.1), and CV is 3, CW 6, CX
*> 7.
*> A reader that ends a word at a space alone refuses each of the three directives.
identification division.
program-id. PB8015A.
procedure division.
>>define cv as(1 + 2)
>>define cw as 9
>>define cw as (2 * 3)override
>>define cx(3 + 4)
>>if cv = 3 and cw = 6 and cx = 7
display "ALL SET"
>>end-if
stop run.
