      *>--- conformance-case
      *> id: goto-in-an-if-of-when-other
      *> rules: [SR-14.9.17.3-3]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: pb1154-goto-in-f3-when-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.17.3 SR3: "A GO TO statement shall not be
      *> specified in a WHEN phrase of an exception-checking PERFORM
      *> statement." The marked statement is in the WHEN OTHER phrase,
      *> in an IF statement. Fails if it is accepted in silence, as by
      *> a compiler that looks only at the WHEN phrases with an
      *> exception-name, or only at the statements that stand directly
      *> in the phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTWOIF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               ADD 1 TO N
           WHEN EC-I-O
               CONTINUE
           WHEN OTHER EXCEPTION
               IF N = 1
<<                 GO TO DONE
               END-IF
           END-PERFORM.
       DONE.
           DISPLAY "END"
           STOP RUN.
