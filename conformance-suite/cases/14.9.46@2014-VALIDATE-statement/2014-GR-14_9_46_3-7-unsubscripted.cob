      *>--- conformance-case
      *> id: 2014-GR-14_9_46_3-7-unsubscripted
      *> rules: [2014-GR-14.9.46.3-7]
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.46.3 GR7 a). A refusal: the entry of
      *> identifier-1 contains an OCCURS clause and identifier-1 is
      *> not subscripted. Conforming control:
      *> 2014-GR-14_9_46_3-7-subscripted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSUBNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  X PIC 99 OCCURS 3.
       PROCEDURE DIVISION.
       M1.
           VALIDATE X
           STOP RUN.
