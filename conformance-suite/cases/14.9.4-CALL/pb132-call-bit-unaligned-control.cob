      *>--- conformance-case
      *> id: pb132-call-bit-unaligned-control
      *> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6, SR-14.9.4.3-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb132-call-bit-unaligned: B is the first item
      *> of the record, so it begins at the first bit of a byte. The
      *> called program finds its five bits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N6C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 B PIC 1(5) USAGE BIT VALUE B"10110".
          02 A PIC 1(3) USAGE BIT VALUE B"010".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB132N6CS" USING B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N6CS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(5) USAGE BIT.
       PROCEDURE DIVISION USING L.
       P1.
           IF L = B"10110" DISPLAY "CALLED" ELSE DISPLAY "WRONG".
           GOBACK.
       END PROGRAM PB132N6CS.
       END PROGRAM PB132N6C.
