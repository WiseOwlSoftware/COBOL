      *>--- conformance-case
      *> id: pb132-call-bit-unaligned
      *> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6, SR-14.9.4.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb132-call-bit-unaligned-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR6 (§2014:14.9.4.2 SR6, §2002:14.8.4.2 SR6):
      *> identifier-2, a bit data item passed by reference, shall be
      *> described such that "it is aligned on a byte boundary"
      *> (kb/Work PB132).
      *> B has no reference modification: its description puts it off
      *> the boundary. It immediately follows an elementary bit data
      *> item of the same level, so its alignment is "at the next bit
      *> position in storage" (§2023:8.5.1.6.3), the fourth bit of
      *> the byte that A begins. A compiler that computes the
      *> alignment from the reference modification alone accepts the
      *> statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 A PIC 1(3) USAGE BIT VALUE B"010".
          02 B PIC 1(5) USAGE BIT VALUE B"10110".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "PB132N6S" USING B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N6S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(5) USAGE BIT.
       PROCEDURE DIVISION USING L.
       P1.
           IF L = B"10110" DISPLAY "CALLED" ELSE DISPLAY "WRONG".
           GOBACK.
       END PROGRAM PB132N6S.
       END PROGRAM PB132N6.
