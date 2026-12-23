      *>--- conformance-case
      *> id: pb8240_long_all_literal_constant_record
      *> rules: [GR-8.3.3.6.4-2, 2014-GR-8.3.1.2.5.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8240. The VALUE clause ALL literal of an item of
      *> a constant record, which COBOL-2014 introduces
      *> (§2014:13.18.15), repeated to 8,400,000 character
      *> positions (§2014:8.3.1.2.5.3 GR2): the number is even, so
      *> a literal of two characters ends whole at the last
      *> position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8240D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-CONSTANT-RECORD CONSTANT RECORD.
          05 W-CR PIC X(8400000) VALUE ALL "CR".
          05 W-CT PIC X(4) VALUE "TAIL".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-CR (1:3) " " W-CR (8399999:2) W-CT.
           STOP RUN.
