*>--- conformance-case
*> id: pb8050_display_directive_operands_before_a_boolean_expression
*> rules: [FMT-7.3.12.2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> kb/Work PB8050. The operands of the DISPLAY directive repeat, each one alternative of the braces
*> (§2023:7.3.12.2), and a boolean operator is the operand's it stands in (§2023:8.8.2): a literal or an arithmetic
*> expression before a boolean expression is an operand of its own. DisplayDirectiveTests holds what each
*> directive transfers; the transfer is at compile time and adds nothing to this program's output.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8050PD.
>>DISPLAY "a" B"1" B-OR B"0"
>>DISPLAY 3 B"1" B-OR B"0"
>>DISPLAY 1 + 1 B"1" B-AND B"0" "z"
>>DISPLAY 3 B-NOT B"0"
PROCEDURE DIVISION.
    DISPLAY "COMPILED"
    STOP RUN.
END PROGRAM PB8050PD.
