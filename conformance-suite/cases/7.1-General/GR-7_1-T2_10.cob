      *>--- conformance-case
      *> id: GR-7_1-T2_10
      *> rules: [GR-7.1-T2.10, 2014-GR-7.1-T1.12, 2002-GR-7-T2.6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:7.1 table 2 (§2014:7.1 table 1, §2002:7, the table of the
      *> stages): the LEAP-SECOND directive is processed in the
      *> compilation stage, whose input is the structured compilation
      *> group. That group "consists of zero, one, or more compilation
      *> units that have been processed by text manipulation"
      *> (§2023:10.1, §2014:10.1, §2002:10), and the lines of a false
      *> path are not there.
      *> "The LEAP-SECOND directive shall not be specified within a
      *> compilation unit" (§2023:7.3.17.3 SR1, §2014:7.3.15.2 SR1,
      *> §2002:7.2.14.2 SR1). The lines above the directive that would
      *> begin one stand in a false path, so the directive precedes the
      *> only compilation unit of the group.
      *> Fails in a compiler that processes the directive on the text
      *> before conditional compilation: it finds the directive in the
      *> program OMITTED.
       >>DEFINE F AS 1
       >>IF F = 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OMITTED.
       >>END-IF
       >>LEAP-SECOND ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSF.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
