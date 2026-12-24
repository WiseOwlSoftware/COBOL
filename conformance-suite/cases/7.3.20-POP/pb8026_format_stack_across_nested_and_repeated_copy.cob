      *>--- conformance-case
      *> id: pb8026_format_stack_across_nested_and_repeated_copy
      *> rules: [GR-7.3.4-3, GR-7.3.20.4-1]
      *> accept: {from: 2023}
      *> files: [PB8026P.cpy, PB8026N.cpy, PB8026O.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.4 GR3: one stack for the compilation group. Fixed form is
      *> saved in the source text and again by each of two COPY statements
      *> of one library text on one line, so three states are saved. The
      *> first is taken off by a POP two library texts deep, the second by a
      *> POP in the source text, which restores fixed form, and after free
      *> form is specified again the third POP restores it again.
      *> Fails if a state is lost or taken twice: a comment line is
      *> read in free form and the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8026C.
       PROCEDURE DIVISION.
       MAIN-PARA.
       >>PUSH SOURCE
           COPY PB8026P. COPY PB8026P.
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE 1".
COPY PB8026N.
>>SOURCE FORMAT IS FREE
DISPLAY "FREE 2".
>>POP SOURCE
      * A comment line of fixed form.
000100     DISPLAY "FIXED 1"
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE 3".
>>POP SOURCE
      * A comment line of fixed form.
000200     DISPLAY "FIXED 2"
           STOP RUN.
