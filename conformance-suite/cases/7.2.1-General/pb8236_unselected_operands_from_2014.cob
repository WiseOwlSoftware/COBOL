      *>--- conformance-case
      *> id: pb8236_unselected_operands_from_2014
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> From 2014 <> is a relational operator (§2014:8.7.5.1;
      *> §2023:8.7.5.1) and a literal may be of zero length
      *> (§2014:8.3.1.2.1.1; §2023:8.3.3.2.2), so the operands
      *> refused at 2002
      *> (pb8236-unselected-if-not-equal-sign-at-2002,
      *> pb8236-unselected-if-zero-length-at-2002) are accepted in
      *> the false path of an IF directive.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8236K.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF 1 = 2
       >>IF 1 <> 2
       >>END-IF
       >>IF "" = "A"
       >>END-IF
       >>DEFINE VV AS ""
       >>END-IF
           DISPLAY "OK".
           STOP RUN.
