      *>--- conformance-case
      *> id: string-delimiter-in-each-sender-85
      *> rules: [1985-GR-VI.6.25.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.25.4 GR4b: a sending item is transferred "until the
      *> character(s) specified by literal-2, or by the content of the
      *> data item referenced by identifier-2, are encountered". The
      *> delimiter is the first character of *AB, so nothing of it
      *> arrives, and EFG begins the receiving item. Fails if a
      *> delimiter at the first position is taken as not found: *ABEFG.
      *> "This behavior is repeated until all occurrences of literal-1
      *> or data items referenced by identifier-1 have been processed",
      *> so each of two sending items before one DELIMITED BY phrase
      *> stops at its own delimiter: A and C. Fails if only the second
      *> is cut (A*BC), or if the first delimiter ends both (A).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STREAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(10) VALUE ALL "X".
       PROCEDURE DIVISION.
       MAIN-P.
           STRING "*AB" DELIMITED BY "*"
                  "EFG" DELIMITED BY SIZE
               INTO R.
           DISPLAY R.
           MOVE ALL "X" TO R.
           STRING "A*B" "C*D" DELIMITED BY "*" INTO R.
           DISPLAY R.
           STOP RUN.
