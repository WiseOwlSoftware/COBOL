      *>--- conformance-case
      *> id: goto-depending-in-perform-when
      *> rules: [SR-14.9.17.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: goto-depending-in-perform-when-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.17.3 SR3: "A GO TO statement shall not be
      *> specified in a WHEN phrase of an exception-checking PERFORM
      *> statement." It holds for both formats; the marked statement
      *> has format 2. Fails if only a GO TO of format 1 is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTDEPW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-I-O
<<             GO TO D1 D2 DEPENDING ON N
           END-PERFORM.
       D1.
           DISPLAY "D1".
       D2.
           DISPLAY "D2"
           STOP RUN.
