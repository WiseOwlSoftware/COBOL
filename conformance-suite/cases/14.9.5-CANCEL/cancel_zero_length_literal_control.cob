*>--- conformance-case
*> id: cancel_zero_length_literal_control
*> rules: [SR-14.9.5.3-2, 2014-SR-14.9.5.2-2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2023:14.9.5.3 SR2 (§2014:14.9.5.2 SR2): "Literal-1 shall be an alphanumeric or national literal and shall not
*> be a zero-length literal." The control of cancel-zero-length-literal: the literal has five characters.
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
    CANCEL "CNZLX". *> <<
END PROGRAM CNZLS.
