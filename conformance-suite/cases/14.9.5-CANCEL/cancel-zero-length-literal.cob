*>--- conformance-case
*> id: cancel-zero-length-literal
*> rules: [SR-14.9.5.3-2, 2014-SR-14.9.5.2-2]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: cancel_zero_length_literal_control
*> source-format: free
*>---
*> §2023:14.9.5.3 SR2 (§2014:14.9.5.2 SR2): "Literal-1 shall be an alphanumeric or national literal and shall not
*> be a zero-length literal." The literal is alphanumeric and has no characters; nothing else in the statement is
*> wrong. The program that has it is not called. Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. CNZLM.
PROCEDURE DIVISION.
    DISPLAY "CANCEL LITERAL"
    GOBACK.
END PROGRAM CNZLM.
IDENTIFICATION DIVISION.
PROGRAM-ID. CNZLS.
PROCEDURE DIVISION.
P1.
    CANCEL "". *> <<
END PROGRAM CNZLS.
