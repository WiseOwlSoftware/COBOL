      *>--- conformance-case
      *> id: pb5577-validate-destination-overlap
      *> rules: [GR-14.9.50.4-9, 2014-GR-14.9.46.3-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR9 (ISO/IEC 1989:2002 §14.8.46.3 GR9): "The
      *> data item referenced by identifier-1 shall not contain or overlap
      *> any data item specified in a DESTINATION clause contained in or
      *> subordinate to the description of identifier-1." OV-A's
      *> DESTINATION names OV-B, which the operand OV-REC contains:
      *> COBOL9098 (kb/Work PB5577).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OV-REC.
          05 OV-A     PIC X DESTINATION OV-B.
          05 OV-B     PIC X.
       PROCEDURE DIVISION.
           VALIDATE OV-REC
           STOP RUN.
