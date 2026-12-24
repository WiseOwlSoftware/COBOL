*>--- conformance-case
*> id: free_form_line_of_255_positions
*> rules: [SR-6.1-3, 2014-SR-6.1-3]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:6.1 item 3 a) (§2014:6.1): a free-form line has up to 255
*> character positions. The line of the DISPLAY statement has 255.
*> The control of free-form-line-of-256-positions.
IDENTIFICATION DIVISION.
PROGRAM-ID. LINE255.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "A"                                                                                                                                                                                                                                               .
    STOP RUN.
