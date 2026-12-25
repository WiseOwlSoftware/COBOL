      *>--- conformance-case
      *> id: GR-7_1-T2_10
      *> rules: [GR-7.1-T2.10, 2014-GR-7.1-T1.12, 2002-GR-7-T2.6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.1 table: LEAP-SECOND acts in the compilation stage,
      *> on the structured compilation group, which does not hold the
      *> false path: the directive is not within the compilation unit
      *> there.
       >>DEFINE F AS 1
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSF.
       PROCEDURE DIVISION.
       >>IF F = 2
       >>LEAP-SECOND ON
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
