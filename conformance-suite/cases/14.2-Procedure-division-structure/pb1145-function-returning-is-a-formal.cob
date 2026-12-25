      *>--- conformance-case
      *> id: pb1145-function-returning-is-a-formal
      *> rules: [SR-14.2.2-6, 2014-SR-14.2.2-6, 2002-SR-14.1.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14-pd-returning-name-legal
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR6: "Data-name-2 shall not be the same as
      *> data-name-1." (§2014:14.2.2 and §2002:14.1.2 likewise.) The
      *> header names its USING data-name A as its RETURNING item.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SNM.
       PROCEDURE DIVISION.
           DISPLAY "RETURNING DATA-NAME"
           GOBACK.
       END PROGRAM S14SNM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SNS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9(4).
       01 R PIC 9(4).
<<     PROCEDURE DIVISION USING A RETURNING A.
           GOBACK.
       END PROGRAM S14SNS.
