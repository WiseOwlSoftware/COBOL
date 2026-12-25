>>SOURCE FORMAT IS FREE
*>--- conformance-case
*> id: directive_first_in_the_compilation_group
*> rules: [2002-GR-7.2.18.2-4, GR-7.3.24.3-4, 2014-GR-7.3.19.2-4]
*> accept: {from: 2002}
*> source-format: fixed
*>---
*> §2002:7.2.18.2 GR4: "A SOURCE FORMAT directive that is the first line of a compilation group or library text may be
*> in either fixed form or free form." This compilation group is given to the compiler as fixed form (`source-format`),
*> and its first line is the directive in free form, from column 1. The lines after it are free form (GR1): the program
*> begins in column 1, and one literal lies past column 72.
*> The library text half of the rule is in directive_first_in_library_text_in_either_form.
*> Fails if the directive in column 1 is taken for a sequence number, or the text after it for fixed form.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFGRP.
PROCEDURE DIVISION.
MAIN-PARA.
DISPLAY "FROM COLUMN 1"
                                                                                DISPLAY "PAST COLUMN 72"
STOP RUN.
