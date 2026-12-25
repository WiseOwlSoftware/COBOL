      *>--- conformance-case
      *> id: s14-call-value-formal-alphanumeric
      *> rules: [2002-SR-14.8.4.2-19, 2014-SR-14.9.4.2-22,
      *>    SR-14.9.4.3-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-value-formal-alphanumeric-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR22: an identifier whose formal is BY VALUE is of
      *> class numeric, object or pointer. X is alphanumeric. No program breaks this rule
      *> alone: conformance (14.8) bars the same operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VFX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X PIC X(4) VALUE "0005".
          05 N PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14VFXS" AS NESTED USING X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VFXS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-A.
       P1.
           IF L-A = 5 DISPLAY "FIVE" END-IF
           GOBACK.
       END PROGRAM S14VFXS.
       END PROGRAM S14VFX.
