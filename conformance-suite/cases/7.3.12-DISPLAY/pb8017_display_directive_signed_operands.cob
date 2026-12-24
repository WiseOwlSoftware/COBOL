*>--- conformance-case
*> id: pb8017_display_directive_signed_operands
*> rules: [FMT-7.3.12.2, SR-8.7.1-p1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:7.3.12.2 writes the operands in braces with an ellipsis, and §2023:8.7.1 has a binary operator immediately
*> preceded and followed by a space, so the minus of 1 -1 is no operator and the directive writes two operands, 1 and
*> the literal -1; a comma and a semicolon separate operands as a space does (§2023:8.3.5 SR2). 1 - 2 is one operand.
*> The lines are written at compile time (DOC-A.1-53); unit DisplayDirectiveTests holds their text. The program runs
*> only when the directives were accepted.
*> Fails if a directive is refused: the minus of 1 -1 is taken as an operator, or the operator of (1 - 2) is not
*> one.
identification division.
program-id. PB8017A.
procedure division.
>>display 1 -1
>>display "a", 5; -3 +4
>>display (1 - 2) 7
display "RAN"
stop run.
