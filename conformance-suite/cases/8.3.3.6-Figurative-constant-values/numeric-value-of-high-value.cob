      *>--- conformance-case
      *> id: numeric-value-of-high-value
      *> rules: [SR-8.3.3.6.3-1, 2014-SR-8.3.1.2.5.2-1,
      *>    2002-SR-8.3.1.2.5.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: numeric-value-of-spaces-control
      *> source-format: fixed
      *>---
      *> §2023:8.3.3.6.3 SR1a: "If the literal is restricted to a
      *> numeric literal, the only figurative constant permitted is
      *> ZERO (ZEROS, ZEROES) without the ALL phrase." The literal of
      *> the VALUE clause of a numeric item is so restricted
      *> (§2023:13.18.63.3 SR2). Here it is HIGH-VALUE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5VALH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 V PIC 9(3) VALUE HIGH-VALUE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
