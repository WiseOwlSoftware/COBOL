      *>--- conformance-case
      *> id: item-with-a-leading-p-is-no-integer-85
      *> rules: [1985-GR-III.2-L2.2]
      *> flag: {kind: syntax, at: [85], why: "the PICTURE of the
      *>    item and the PERFORM statement are in the program"}
      *> control: item-with-a-leading-p-is-no-integer-85-control
      *> source-format: fixed
      *>---
      *> §1985:III.2 GRL2.2: an integer is "A numeric data item defined
      *> in the Data Division that does not include any digit positions
      *> to the right of the decimal point." The one digit of F,
      *> PICTURE P9, stands in the second position to the right of the
      *> point, so F is no integer, though its PICTURE has no V, and
      *> the marked statement asks for one (§1985:VI.6.21.3 SR4).
      *> Fails if only the symbol V makes an item no integer, or if
      *> every PICTURE with P is taken for an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LEADP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC P9 VALUE .01.
       01  G PIC 9P VALUE 10.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         PERFORM P1 F TIMES.
           DISPLAY "DONE".
           STOP RUN.
       P1.
           DISPLAY "P".
