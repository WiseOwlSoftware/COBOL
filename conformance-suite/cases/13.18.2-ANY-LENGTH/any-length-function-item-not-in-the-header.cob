      *>--- conformance-case
      *> id: any-length-function-item-not-in-the-header
      *> rules: [2002-SR-13.16.2.2-3, 2014-SR-13.18.2.2-4,
      *>    SR-13.18.2.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: any-length-function-item-not-in-the-header-control
      *> source-format: fixed
      *>---
      *> §2002:13.16.2.2 SR3 (§2014:13.18.2.2 SR4, §2023:13.18.2.3 SR4):
      *> in a function the subject of the entry shall be referenced in
      *> the procedure division header as a formal parameter with the BY
      *> REFERENCE phrase.
      *> The item is not in the header.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. ALFNREFF.
       DATA DIVISION.
       LINKAGE SECTION.
       01  K PIC X.
<<     01  L PIC X ANY LENGTH.
       01  R PIC X.
       PROCEDURE DIVISION USING K RETURNING R.
       MAIN-F.
           MOVE "A" TO R
           GOBACK.
       END FUNCTION ALFNREFF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALFNREF.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM ALFNREF.
