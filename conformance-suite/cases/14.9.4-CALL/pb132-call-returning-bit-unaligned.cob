      *>--- conformance-case
      *> id: pb132-call-returning-bit-unaligned
      *> rules: [SR-14.9.4.3-8, 2014-SR-14.9.4.2-8,
      *>    2002-SR-14.8.4.2-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb132-call-returning-bit-unaligned-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR8 (§2014:14.9.4.2 SR8, §2002:14.8.4.2 SR8):
      *> identifier-3, a bit data item, "shall be described such that
      *> it is aligned on a byte boundary". B has no ALIGNED clause
      *> and follows the five bits of A in one record, so it starts
      *> at the sixth bit of a byte. No subscript or reference
      *> modification stands here. Fails if the alignment is taken
      *> from the reference modification alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 A PIC 1(5) USAGE BIT VALUE B"00000".
          02 B PIC 1(5) USAGE BIT VALUE B"00000".
       PROCEDURE DIVISION.
       MAIN.
<<         CALL "PB132N12S" RETURNING B
           IF A = B"10101" DISPLAY "A RETURNED" END-IF
           IF B = B"00000" DISPLAY "B KEPT" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N12S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(5) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
       P1.
           MOVE B"10101" TO L
           GOBACK.
       END PROGRAM PB132N12S.
       END PROGRAM PB132N12.
