      *>--- conformance-case
      *> id: replace-debugging-line-in-pseudo-text-2-85
      *> rules: [1985-GR-XII.3.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XII.3.4 GR8: "Debugging lines are permitted in
      *> pseudo-text."
      *> The second line of pseudo-text-2 is a debugging line. The
      *> program is compiled WITH DEBUGGING MODE, where a debugging line
      *> is source text, so both statements are executed. A compiler
      *> that permits the line in pseudo-text-1 alone, or takes its D
      *> for a word, refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPLDEBUG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
           REPLACE ==XX== BY ==DISPLAY "ONE"
      D    DISPLAY "TWO"==.
       MAIN-P.
           XX.
           STOP RUN.
