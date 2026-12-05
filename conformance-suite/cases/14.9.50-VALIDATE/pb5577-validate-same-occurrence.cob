      *>--- conformance-case
      *> id: pb5577-validate-same-occurrence
      *> rules: [GR-14.9.50.4-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR9 (ISO/IEC 1989:2002 §14.8.46.3 GR9): "The
      *> data item referenced by identifier-1 shall not contain or overlap
      *> any data item specified in a DESTINATION clause contained in or
      *> subordinate to the description of identifier-1." A's DESTINATION
      *> names B OF ENT(2), which the operand ENT(2) contains: COBOL9098
      *> (kb/Work PB5577 review R1-2; the other occurrence is legal,
      *> pb5577-validate-other-occurrence).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577SO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 3.
             10 A       PIC 9 DESTINATION B OF ENT(2).
             10 B       PIC 9.
       PROCEDURE DIVISION.
           VALIDATE ENT(2)
           STOP RUN.
