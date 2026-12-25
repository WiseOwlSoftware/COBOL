000100 >>SOURCE FORMAT IS FREE
*>--- conformance-case
*> id: fixed_directive_first_in_the_compilation_group
*> rules: [2002-GR-7.2.18.2-4, GR-7.3.24.3-4, 2014-GR-7.3.19.2-4]
*> accept: {from: 2002}
*> source-format: fixed
*>---
*> §2002:7.2.18.2 GR4: "A SOURCE FORMAT directive that is the first line of a compilation group or library text may be
*> in either fixed form or free form." The first line of this compilation group is the directive in fixed form, with a
*> sequence number before it. The lines after it are free form (GR1): the program begins in column 1, and one literal lies
*> past column 72.
*> The free form is in directive_first_in_the_compilation_group.
*> Fails if the sequence number is taken for text, or the lines after the directive for fixed form.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFGRPX.
PROCEDURE DIVISION.
MAIN-PARA.
DISPLAY "FROM COLUMN 1"
                                                                                DISPLAY "PAST COLUMN 72"
STOP RUN.
