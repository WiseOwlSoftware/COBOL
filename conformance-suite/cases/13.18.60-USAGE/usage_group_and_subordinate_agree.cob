      *>--- conformance-case
      *> id: usage_group_and_subordinate_agree
      *> rules: [SR-13.18.60.3-2, 2014-SR-13.18.60.2-2,
      *>    2002-SR-13.16.58.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR2: "If the USAGE clause is written in the
      *> data description entry for a group item, it may also be
      *> written in the data description entry for any subordinate
      *> elementary item or group item, but the same usage shall be
      *> specified in both entries."
      *> The control of usage-subordinate-contradicts-group: the same
      *> program with the violation removed (the subordinate entry
      *> specifies the usage of the group).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C028.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE COMPUTATIONAL.
           05  A PIC 9(4).
           05  B PIC 9(4) USAGE COMPUTATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
