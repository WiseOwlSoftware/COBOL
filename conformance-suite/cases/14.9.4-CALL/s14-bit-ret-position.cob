      *>--- conformance-case
      *> id: s14-bit-ret-position
      *> rules: [2002-SR-14.8.4.2-8, 2014-SR-14.9.4.2-8, SR-14.9.4.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-bit-returning-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR8, §2002:14.8.4.2 SR8: the
      *> leftmost position on the marked line is a data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITRETPOSITION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(30) VALUE "S14BITRETPOSITIONS".
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 9.
       01 K PIC 9 VALUE 8.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"10100101".
       01 B PIC 1(24) USAGE BIT VALUE B"101001011010010110100101".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S14BITRETPOSITIONS" RETURNING BT (2)
<<         CALL "S14BITRETPOSITIONS" RETURNING B (J:8)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITRETPOSITIONS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
       P1.
           MOVE B"10100101" TO L
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14BITRETPOSITIONS.
       END PROGRAM S14BITRETPOSITION.
