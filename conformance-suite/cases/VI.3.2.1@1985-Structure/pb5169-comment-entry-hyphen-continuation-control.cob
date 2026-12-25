      *>--- conformance-case
      *> id: pb5169-comment-entry-hyphen-continuation-control
      *> rules: [1985-SR-VI.3.2.1.2-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.3.2.1.2 SR1: "The continuation of the comment-entry
      *> by the use of the hyphen in the indicator area is not
      *> permitted; however, the comment-entry may be contained on one
      *> or more lines." The program without the violation; the control
      *> of pb5169-comment-entry-hyphen-continuation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WADC.
       AUTHOR. A NAME THAT IS BROKEN IN THE MIDDLE OF A WO
           RD AND CONTINUED WITH A HYPHEN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
