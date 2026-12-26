      *>--- conformance-case
      *> id: pb132-call-returning-bit-unaligned-control
      *> rules: [SR-14.9.4.3-8, 2014-SR-14.9.4.2-8,
      *>    2002-SR-14.8.4.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb132-call-returning-bit-unaligned: the
      *> returning item is A, the first item of the record, which
      *> starts on a byte. The called program returns 10101 into it,
      *> and B, the next five bits, keeps its zeros.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB132N12.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          02 A PIC 1(5) USAGE BIT VALUE B"00000".
          02 B PIC 1(5) USAGE BIT VALUE B"00000".
       PROCEDURE DIVISION.
       MAIN.
           CALL "PB132N12S" RETURNING A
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
