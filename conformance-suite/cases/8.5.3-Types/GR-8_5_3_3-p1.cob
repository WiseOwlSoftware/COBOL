      *>--- conformance-case
      *> id: GR-8_5_3_3-p1
      *> rules: [GR-8.5.3.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.3.3 (GR-8.5.3.3-p1): "Like weakly-typed items,
      *> strongly-typed group items have the characteristics of their
      *> corresponding type declarations. Additionally, use of a ..."
      *> JUSTIFIED, SIGN and BLANK WHEN ZERO come through a strong
      *> type: losing one changes the line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-S TYPEDEF STRONG.
          05 SA PIC X(3) JUSTIFIED RIGHT.
          05 SB PIC S9(2) SIGN LEADING SEPARATE.
          05 SC PIC 9(2) BLANK WHEN ZERO.
       01 S TYPE T-S.
       01 L PIC 99.
       PROCEDURE DIVISION.
           MOVE "A" TO SA OF S
           MOVE -4 TO SB OF S
           MOVE 0 TO SC OF S
           MOVE FUNCTION LENGTH(S) TO L
           DISPLAY "[" SA OF S "][" SB OF S "][" SC OF S "] " L
           STOP RUN.
