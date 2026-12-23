*>--- conformance-case
*> id: pb8020-display-directive-no-operand
*> rules: [FMT-7.3.12.2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:7.3.12.2 writes the operands of the DISPLAY directive in braces with an ellipsis, so one is written at
*> least; without one it is refused, COBOL1911, and the message says what an operand is.
identification division.
program-id. PB8020A.
procedure division.
>>display
stop run.
