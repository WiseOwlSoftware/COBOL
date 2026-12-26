      *>--- conformance-case
      *> id: call-content-to-a-later-value-formal
      *> rules: [2002-SR-14.8.4.2-16, 2014-SR-14.9.4.2-19,
      *>    SR-14.9.4.3-19]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: call-content-to-a-later-value-formal-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR19 (§2002:14.8.4.2 SR16, §2023:14.9.4.3 SR19):
      *> "If the BY CONTENT or BY REFERENCE phrase is specified or
      *> implied for an argument, the BY REFERENCE phrase shall be
      *> specified for the corresponding formal parameter".
      *> Both arguments have the BY CONTENT phrase. The formal parameter
      *> of W-A is BY REFERENCE and that of W-B BY VALUE.
      *> Fails if only the first argument is compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031CL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-A PIC 9(4) VALUE 5.
       01 W-B PIC 9(4) VALUE 6.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "M1031CLS" AS NESTED USING BY CONTENT W-A
<<             BY CONTENT W-B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031CLS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-A PIC 9(4).
       01 L-B PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE L-A
           BY VALUE L-B.
       P1.
           IF L-A = 5 AND L-B = 6 DISPLAY "FIVE SIX" END-IF
           GOBACK.
       END PROGRAM M1031CLS.
       END PROGRAM M1031CL.
