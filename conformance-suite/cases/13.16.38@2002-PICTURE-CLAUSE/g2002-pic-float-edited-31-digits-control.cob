      *>--- conformance-case
      *> id: g2002-pic-float-edited-31-digits-control
      *> rules: [2002-SR-13.16.38.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of g2002-pic-float-edited-significand-32-refused
      *> and g2002-pic-float-edited-digits-total-refused.
      *> §2002:13.16.38.2 SR6: "the number of digit positions described
      *> by character-string-1 shall range from 1 through 31."
      *> +9(29)E+99 describes 29 + 2 = 31.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2PFB31.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC +9(29)E+99.
       PROCEDURE DIVISION.
           DISPLAY "NOT REFUSED"
           STOP RUN.
