*>--- conformance-case
*> id: turn_directive_free_form
*> rules: [SR-7.3.3-4, 2014-SR-7.3.2-4, 2002-SR-7.2.2-4]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:7.3.3 SR4: in free form a directive is followed by
*> nothing here.
*> The control of word-after-a-directive-free-form.
IDENTIFICATION DIVISION.
PROGRAM-ID. TURNFREE.
PROCEDURE DIVISION.
>>TURN EC-ALL CHECKING OFF
    DISPLAY "DONE"
    STOP RUN.
