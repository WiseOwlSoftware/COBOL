      *>--- conformance-case
      *> id: s14-bit-use-fraction
      *> rules: [SR-14.9.4.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: s14-bit-using-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR6: the position is an expression whose result
      *> is a positive integer; on the marked line it is 9.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITUSEFRACTION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(30) VALUE "S14BITUSEFRACTIONS".
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 9.
       01 K PIC 9 VALUE 8.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"10100101".
       01 B PIC 1(24) USAGE BIT VALUE B"101001011010010110100101".
       PROCEDURE DIVISION.
       MAIN.
           CALL PN USING BT (2)
<<         CALL PN USING B (19 / 2:8)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITUSEFRACTIONS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14BITUSEFRACTIONS.
       END PROGRAM S14BITUSEFRACTION.
