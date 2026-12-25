      *>--- conformance-case
      *> id: pb1249-linkage-item-not-referenceable
      *> rules: [SR-13.7.3-4, 2014-SR-13.7.2-4, 2002-SR-13.6.2-4,
      *>    1985-GR-X.5.1-4]
      *> flag: {kind: syntax, at: {from: 85}, why: "the header, the linkage section and the reference are all written in the source element"}
      *> control: pb1249-linkage-item-not-referenceable-ok
      *> source-format: fixed
      *>---
      * §2023:13.7.3 SR4: "a data item defined in the linkage section of a
      * source element may be referenced within the procedure division of
      * that source element if, and only if, it satisfies one of the
      * following conditions" (§2002:13.6.2 SR4 and §2014:13.7.2 SR4 say
      * the same of their conditions.)
      * L-Z is no operand of the header and satisfies no other condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A       PIC 9(4) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB1249N1C" USING A.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1249N1C.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A     PIC 9(4).
       01  L-Z     PIC 9(4).
       PROCEDURE DIVISION USING L-A.
       SUB-P.
<<         MOVE 5 TO L-Z.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM PB1249N1C.
       END PROGRAM PB1249N1.
