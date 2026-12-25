      *>--- conformance-case
      *> id: s14-bit-ret-length
      *> rules: [2002-SR-14.8.4.2-8, 2014-SR-14.9.4.2-8]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: s14-bit-returning-ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.4.2 SR8: the reference modification consists of
      *> literals; the length on the marked line is a data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITRETLENGTH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(30) VALUE "S14BITRETLENGTHS".
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 9.
       01 K PIC 9 VALUE 8.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"10100101".
       01 B PIC 1(24) USAGE BIT VALUE B"101001011010010110100101".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S14BITRETLENGTHS" RETURNING BT (2)
<<         CALL "S14BITRETLENGTHS" RETURNING B (9:K)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITRETLENGTHS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
       P1.
           MOVE B"10100101" TO L
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14BITRETLENGTHS.
       END PROGRAM S14BITRETLENGTH.
