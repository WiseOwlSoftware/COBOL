      *>--- conformance-case
      *> id: 2002-GR-7-T2_6-2
      *> rules: [2002-GR-7-T2.6, 2014-GR-7.1-T1.12]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2, the LEAP-SECOND directive: it acts in the
      *> compilation stage, on the structured compilation group
      *> (§2002:7 p4), which does not hold the false path of an >>IF.
      *> The directive may not stand within a compilation unit
      *> (§2002:7.2.14.2 SR1); in a false path it is not there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSF.
       PROCEDURE DIVISION.
       >>IF 1 = 2
       >>LEAP-SECOND ON
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
