      *>--- conformance-case
      *> id: strong14-pd-returning-name-legal
      *> rules: [SR-14.2.2-6, 2014-SR-14.2.2-6, 2002-SR-14.1.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR6: "Data-name-2 shall not be the same as
      *> data-name-1." (§2014:14.2.2 SR6 and §2002:14.1.2 SR6
      *> likewise.) The RETURNING data-name R is not the USING
      *> data-name A. The program that has the header is not called.
      *> The control of the flagged test. Fails if the header is
      *> refused.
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
       PROCEDURE DIVISION USING A RETURNING R.
           GOBACK.
       END PROGRAM S14SNS.
