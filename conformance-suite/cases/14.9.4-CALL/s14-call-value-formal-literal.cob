      *>--- conformance-case
      *> id: s14-call-value-formal-literal
      *> rules: [2002-SR-14.8.4.2-20, 2014-SR-14.9.4.2-23,
      *>    SR-14.9.4.3-23]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-value-formal-literal-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR23: a literal whose formal is BY VALUE is
      *> numeric. No program breaks this rule
      *> alone: conformance (14.8) bars the same operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VFL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "S14VFLS" AS NESTED USING "5"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14VFLS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       PROCEDURE DIVISION USING BY VALUE L-A.
       P1.
           IF L-A = 5 DISPLAY "FIVE" END-IF
           GOBACK.
       END PROGRAM S14VFLS.
       END PROGRAM S14VFL.
