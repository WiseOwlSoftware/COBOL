*>--- conformance-case
*> id: pb8017-display-directive-operator-without-its-space
*> rules: [SR-7.3.12.3-2, SR-8.7.1-p1]
*> source-format: free
*> portable: unverified
*>---
*> §2023:8.7.1: a binary operator is immediately preceded and followed by a space. Inside parentheses there is no
*> list of operands, so the minus of (1 -2) can only be an operator without its space: refused, COBOL2993. The
*> control is pb8017_display_directive_signed_operands.
identification division.
program-id. PB8017B.
procedure division.
>>display (1 -2)
stop run.
