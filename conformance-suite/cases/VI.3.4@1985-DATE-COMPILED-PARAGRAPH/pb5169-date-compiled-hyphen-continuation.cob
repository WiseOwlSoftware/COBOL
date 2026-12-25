      *>--- conformance-case
      *> id: pb5169-date-compiled-hyphen-continuation
      *> rules: [1985-SR-VI.3.4.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5169-date-compiled-hyphen-continuation-control
      *> source-format: fixed
      *>---
      *> §1985:VI.3.4.3 SR1: "The continuation of the comment-entry by
      *> the use of the hyphen in the indicator area is not permitted;
      *> however, the comment-entry may be contained on one or more
      *> lines." The second line of the DATE-COMPILED entry has a
      *> hyphen in the indicator area.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WAEF.
       DATE-COMPILED. TODAY, A DATE THAT IS BROKEN IN A WO
<<    -    RD AND CONTINUED WITH A HYPHEN.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
