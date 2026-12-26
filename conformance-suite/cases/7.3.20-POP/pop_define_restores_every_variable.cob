*>--- conformance-case
*> id: pop_define_restores_every_variable
*> rules: [GR-7.3.20.4-1, GR-7.3.22.4-3]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.20.4 GR1: POP restores the state PUSH saved, of every instance of the DEFINE directive: V1 and V3 have
*> their first values again, V2, undefined after the PUSH, is defined, and V4, defined after it, is not.
*> Fails if one variable alone is restored, or a variable defined after the PUSH stays: nothing is shown.
identification division.
program-id. POPDEFS.
procedure division.
>>define v1 as 1
>>define v2 as "a"
>>define v3 as B"1"
>>push define
>>define v1 as 2 override
>>define v2 off
>>define v3 as B"0" override
>>define v4 as 4
>>pop define
>>if v1 = 1 and v2 = "a" and v3 = B"1" and v4 is not defined
display "ALL RESTORED"
>>end-if
stop run.
