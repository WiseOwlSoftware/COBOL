*>--- conformance-case
*> id: pb4548_concatenate_figurative_zero
*> rules: [SR-8.8.3.2-1, GR-8.8.3.3-1, GR-8.3.3.6.4-3, GR-8.3.3.6.4-4, 2014-SR-8.8.3.2-1, 2014-GR-8.8.3.3-1,
*>    2014-GR-8.3.1.2.5.3-2, 2014-GR-8.3.1.2.5.3-3]
*> accept: {from: 2014}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB4548, PB4613. Fails on the fault that record is of: "A" & ZERO is refused: "only literals with the same category
*> can be concatenated".
*> The program is legal and displays `[A0B]`: ZERO in the concatenation is one character (rule 3 a) of 8.3.3.6.4), it
*> represents the alphanumeric character '0' because the other operand is alphanumeric, and the expression is an alphanumeric
*> literal.
*> §2023:8.8.3.2: "except that a figurative constant may be specified as one or both operands"
*> §2023:8.8.3.3: "when one of the operands is a figurative constant, the class of the literal or concatenation expression
*> that constitutes the other operand"
*> §2023:8.3.3.6.4: "When a figurative constant is specified in a concatenation expression, the length of the string is one
*> character"
*> §2023:8.3.3.6.4: "The zero format represents the numeric value '0', one or more of the boolean character '0', or one or
*> more of the character '0' in the computer's runtime coded character set, depending on context"
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4548FN.
PROCEDURE DIVISION.
DISPLAY "[" "A" & ZERO & "B" "]"
STOP RUN.
