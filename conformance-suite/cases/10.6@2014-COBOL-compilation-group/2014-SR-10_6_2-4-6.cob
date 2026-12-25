      *>--- conformance-case
      *> id: 2014-SR-10_6_2-4-6
      *> rules: [2014-SR-10.6.2-4, 2002-SR-10.5.2-5, SR-10.6.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-10_6_2-4-6-control
      *> source-format: fixed
      *>---
      *> §2014:10.6.2 SR4 - "The procedure division shall contain only a
      *> procedure division header": a statement follows the header, on
      *> its line.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G1P IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 9(4).
       01 R PIC 9.
<<     PROCEDURE DIVISION USING L RETURNING R. CONTINUE.
       END FUNCTION G1P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       PROCEDURE DIVISION.
           DISPLAY "RAN"
           STOP RUN.
       END PROGRAM MAINP.
