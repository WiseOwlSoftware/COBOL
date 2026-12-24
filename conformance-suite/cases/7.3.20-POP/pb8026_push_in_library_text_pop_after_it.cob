      *>--- conformance-case
      *> id: pb8026_push_in_library_text_pop_after_it
      *> rules: [GR-7.3.4-3, GR-7.3.20.4-1]
      *> accept: {from: 2023}
      *> files: [PB8026P.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.3.4 GR3: "A 'stack' is maintained that the state of a
      *> directive may be pushed on to. A subsequent POP directive removes
      *> the item from the stack and restores the state of the directive to
      *> that when it was pushed." The PUSH stands in library text and the
      *> POP after the COPY statement: it restores fixed form, the format
      *> in effect at the PUSH (§2023:7.3.24.3 GR3), so the comment line and
      *> the sequence number after it are read as fixed form has them. The
      *> end of the library text reverts the format in effect
      *> (§2023:7.3.24.3 GR5), not the saved state.
      *> Fails if the end of the library text takes the saved state
      *> with it: the comment line is read in free form and the program
      *> is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8026A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COPY PB8026P.
       >>SOURCE FORMAT IS FREE
DISPLAY "FREE".
>>POP SOURCE
      * A comment line of fixed form.
000100     DISPLAY "FIXED"
           STOP RUN.
