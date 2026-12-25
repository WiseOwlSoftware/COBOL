      *>--- conformance-case
      *> id: invoke-universal-by-value
      *> rules: [2002-SR-14.8.22.2-6, 2014-SR-14.9.22.2-6,
      *>    SR-14.9.23.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-universal-by-value-control
      *>---
      *> The leg of §2002:14.8.22.2 SR6, §2014:14.9.22.2 SR6,
      *> §2023:14.9.23.3 SR6: the BY VALUE phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IVUVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 N PIC 9(4) VALUE 1.
       01 L PIC 9 VALUE 1.
       01 BT.
          05 B9 PIC 1(8) USAGE BIT OCCURS 3.
       01 BG.
          05 B8 PIC 1(16) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF U NOT = NULL
<<             INVOKE U "M" USING BY VALUE N
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
