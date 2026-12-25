      *>--- conformance-case
      *> id: SR-14_8_3_3-p1-reverse
      *> rules: [2002-SR-14.7.2.2-p1, 2014-SR-14.8.2.2-p1,
      *>    SR-14.8.3.3-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: SR-14_8_3_3-p1-reverse-ok
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.3 (§2014:14.8.2.2, §2002:14.7.2.2), returning
      *> items: "If either of the operands is an object reference, the
      *> corresponding item shall be an object reference". The receiving
      *> item is one and the sending item is not. The control makes both
      *> object references. Fails if the marked line is accepted in
      *> silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETOBJ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       M-P.
<<         CALL "RETSUB8" AS NESTED RETURNING A
           DISPLAY "DONE".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETSUB8.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(8).
       PROCEDURE DIVISION RETURNING L.
       S-P.
           GOBACK.
       END PROGRAM RETSUB8.
       END PROGRAM RETOBJ2.
