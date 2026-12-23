      *>--- conformance-case
      *> id: 2002-GR-7-T2_6-3
      *> rules: [2002-GR-7-T2.6, 2014-GR-7.1-T1.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7 Table 2, §2002:7.2.14.2 SR1, the refused side: the
      *> same LEAP-SECOND directive in a true path stands within a
      *> compilation unit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSF.
       PROCEDURE DIVISION.
       >>IF 1 = 1
       >>LEAP-SECOND ON
       >>END-IF
           DISPLAY "OK"
           STOP RUN.
