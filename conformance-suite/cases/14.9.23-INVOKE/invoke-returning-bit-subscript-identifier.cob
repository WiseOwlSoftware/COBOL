      *>--- conformance-case
      *> id: invoke-returning-bit-subscript-identifier
      *> rules: [2002-SR-14.8.22.2-12, 2014-SR-14.9.22.2-12,
      *>    SR-14.9.23.3-12]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-returning-bit-subscript-identifier-control
      *>---
      *> The leg of §2002:14.8.22.2 SR12, §2014:14.9.22.2 SR12,
      *> §2023:14.9.23.3 SR12: identifier-4, the returning item, is a
      *> bit item with a subscript that is an identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IVRBSU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 L PIC 9 VALUE 1.
       01 BT.
          05 B9 PIC 1(8) USAGE BIT OCCURS 3.
       01 BG.
          05 H1 PIC 1 USAGE BIT.
          05 H2 PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF U NOT = NULL
<<             INVOKE U "M" RETURNING B9(L)
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
