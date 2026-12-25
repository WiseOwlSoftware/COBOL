      *>--- conformance-case
      *> id: call-nested-by-reference-bit-variable-subscript
      *> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6,
      *>    SR-14.9.4.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: call-nested-by-reference-bit-variable-subscript-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR6 (§2014:14.9.4.2 SR6, §2002:14.8.4.2 SR6),
      *> under the heading of every format: the subscript of a bit data
      *> item that is passed BY REFERENCE is a fixed-point numeric
      *> literal or an expression of such literals. This is the format
      *> with AS, whose NESTED phrase names the contained program; the
      *> subscript on the marked line is a data item. The control
      *> writes 1 + 1. Fails if a compiler checks the bit item only in
      *> a CALL without AS and accepts the marked statement in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"11110000".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "P3NUBS" AS NESTED USING BY REFERENCE BT (I)
           IF BT (1) = B"11110000" AND BT (3) = B"11110000"
               DISPLAY "FIRST AND THIRD KEPT" END-IF
           IF BT (2) = B"10100101" DISPLAY "SECOND CHANGED" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NUBS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
       P1.
           MOVE B"10100101" TO L
           GOBACK.
       END PROGRAM P3NUBS.
       END PROGRAM P3NUB.
