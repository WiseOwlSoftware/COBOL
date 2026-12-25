      *>--- conformance-case
      *> id: l1c05-oo-strong-type-other-name-control
      *> rules: [GR-9.3.8.2.3-7, 2014-GR-9.3.8.1.2-7,
      *>    2002-GR-9.3.7.1.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c05-oo-strong-type-other-name: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C05VIK.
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
       END INTERFACE L1C05VIK.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1C05VCK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C05VIK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C05VIK.
       PROCEDURE DIVISION.
       METHOD-ID. SWAPT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 TT-F PIC X(4).
       01 TU TYPEDEF STRONG.
          05 TU-F PIC X(4).
       01 LK-P TYPE TT.
       01 LK-R TYPE TT.
       PROCEDURE DIVISION USING LK-P RETURNING LK-R.
       MAIN.
           CONTINUE.
       END METHOD SWAPT.
       END OBJECT.
       END CLASS L1C05VCK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05VIMK.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM L1C05VIMK.
