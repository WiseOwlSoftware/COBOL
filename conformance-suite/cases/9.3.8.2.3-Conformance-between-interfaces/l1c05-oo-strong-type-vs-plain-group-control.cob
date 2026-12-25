      *>--- conformance-case
      *> id: l1c05-oo-strong-type-vs-plain-group-control
      *> rules: [GR-9.3.8.2.3-7, GR-9.3.8.2.3-p3, 2014-GR-9.3.8.1.2-7,
      *>    2014-GR-9.3.8.1.2-p2, 2002-GR-9.3.7.1.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c05-oo-strong-type-vs-plain-group: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05WIK.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-P TYPE TT.
       01 LK-R TYPE TT.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       END METHOD SWAPT.
       END INTERFACE L1C05WIK.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05WCK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C05WIK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05WIK.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 LK-P TYPE TT.
       01 LK-R TYPE TT.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       MAIN.
           CONTINUE.
       END METHOD SWAPT.
       END OBJECT.
       END CLASS L1C05WCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05WIMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM L1C05WIMK.
