*>--- conformance-case
*> id: free-form-line-of-256-positions
*> rules: [SR-6.1-3, 2014-SR-6.1-3, 2002-SR-6-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: free_form_line_of_255_positions
*> source-format: free
*>---
*> §2023:6.1 item 3 a): the number of character positions on a
*> free-form line ranges "from a minimum of 0 to a maximum of
*> 255". The marked line has 256.
*> Fails if the marked line is accepted in silence.
IDENTIFICATION DIVISION.
PROGRAM-ID. LINE255.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "A"                                                                                                                                                                                                                                          . *> <<
    STOP RUN.
