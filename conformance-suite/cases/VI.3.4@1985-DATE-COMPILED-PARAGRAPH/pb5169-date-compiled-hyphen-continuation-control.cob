      *>--- conformance-case
      *> id: pb5169-date-compiled-hyphen-continuation-control
      *> rules: [1985-SR-VI.3.4.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.3.4.3 SR1: "The continuation of the comment-entry by
      *> the use of the hyphen in the indicator area is not permitted;
      *> however, the comment-entry may be contained on one or more
      *> lines." The program without the violation; the control of
      *> pb5169-date-compiled-hyphen-continuation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAEC.
       DATE-COMPILED. TODAY, A DATE THAT IS BROKEN IN A WO
           RD AND CONTINUED WITH A HYPHEN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
