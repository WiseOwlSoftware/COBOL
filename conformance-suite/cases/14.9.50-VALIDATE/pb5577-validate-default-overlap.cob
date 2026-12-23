      *>--- conformance-case
      *> id: pb5577-validate-default-overlap
      *> rules: [GR-14.9.50.4-10, 2014-GR-14.9.46.3-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.50.4 GR10 (ISO/IEC 1989:2002 §14.8.46.3 GR10): the
      *> operand shall not contain or overlap a data item specified in a
      *> DEFAULT clause within it unless the clause follows that item's
      *> description. OV-C's DEFAULT names OV-D, described after it inside
      *> the operand OV-REC: COBOL9098 (kb/Work PB5577).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OV-REC.
          05 OV-C     PIC X DEFAULT OV-D DESTINATION L-C.
          05 OV-D     PIC X.
       01 L-C         PIC X.
       PROCEDURE DIVISION.
           VALIDATE OV-REC
           STOP RUN.
