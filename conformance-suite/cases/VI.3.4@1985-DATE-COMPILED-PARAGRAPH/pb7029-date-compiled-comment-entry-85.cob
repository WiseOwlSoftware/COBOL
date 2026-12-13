      *>--- conformance-case
      *> id: pb7029-date-compiled-comment-entry-85
      *> rules: [1985-GR-VI.3.4.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.3.4.2, DATE-COMPILED. [ comment-entry ] ..., and §1985:VI.3.4.3 SR1, the comment-entry
      *> "may be contained on one or more lines". §1985:VI.3.4.4 GR1, the paragraph "is replaced during
      *> compilation with a paragraph of the form DATE-COMPILED. current date." The replacement is a
      *> change of the source text and shows in no run, so the program must translate and run with the
      *> paragraph written with a comment-entry of two lines, and run as if the replacement paragraph
      *> stood there. Expected: COMPILED.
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
