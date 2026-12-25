      *>--- conformance-case
      *> id: go-to-not-last-in-an-if
      *> rules: [2002-SR-14.8.16.2-2, 2014-SR-14.9.16.2-2,
      *>    SR-14.9.17.3-2, 1985-SR-VI.6.15.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: go-to-not-last-in-an-if-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.17.3 SR2 (§2014:14.9.16.2 SR2, §2002:14.8.16.2
      *> SR2): "If a GO TO statement represented by format 1 appears
      *> in a consecutive sequence of imperative statements within a
      *> sentence, it shall appear as the last statement in that
      *> sequence." (§1985:VI.6.15.3 SR4 the same.) The sequence is
      *> the statement-1 of an IF statement. Fails if the marked line
      *> is accepted in silence, as by a compiler that looks only at
      *> the statements that stand directly in the sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTNLIF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "S".
           IF N = 1
<<             GO TO PARA-A DISPLAY "T"
           END-IF.
           DISPLAY "U".
       PARA-A.
           DISPLAY "A".
           STOP RUN.
