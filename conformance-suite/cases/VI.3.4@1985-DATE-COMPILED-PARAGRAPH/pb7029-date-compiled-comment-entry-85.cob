      *>--- conformance-case
      *> id: pb7029-date-compiled-comment-entry-85
      *> rules: [1985-SR-VI.3.4.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.3.4.2, DATE-COMPILED. [ comment-entry ] ..., and §1985:VI.3.4.3 SR1, "the
      *> comment-entry may be contained on one or more lines". The paragraph is written with a
      *> comment-entry of two lines (its replacement by the current date, §1985:VI.3.4.4 GR1, shows in
      *> the listing only, never in a run), so the program must translate and run. Expected: COMPILED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DATECOMP.
       DATE-WRITTEN. 12 DECEMBER 1985.
       DATE-COMPILED. THE DATE OF THE COMPILATION
           REPLACES THIS COMMENT ENTRY.
       SECURITY. NONE.
       PROCEDURE DIVISION.
       D1.
           DISPLAY "COMPILED".
           STOP RUN.
