*>--- conformance-case
*> id: word-after-a-directive-free-form
*> rules: [SR-7.3.3-4, 2014-SR-7.3.2-4, 2002-SR-7.2.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: turn_directive_free_form
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:7.3.3 SR4: "When the reference format is free-form, a
*> compiler directive may be followed only by space characters and
*> an optional inline comment."
*> Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. TURNFREE.
PROCEDURE DIVISION.
>>TURN EC-ALL CHECKING OFF JUNK *> <<
    DISPLAY "DONE"
    STOP RUN.
