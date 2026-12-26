      *>--- conformance-case
      *> id: 2014-GR-13_18_1_3-1
      *> rules: [GR-13.18.1.4-1, 2014-GR-13.18.1.3-1,
      *>    2002-GR-13.16.1.3-1, GR-8.5.1.6.3-p1, 2014-GR-8.5.1.5.3-p1,
      *>    2002-GR-8.5.1.5.3-p1, 2014-GR-13.18.60.3-1,
      *>    GR-13.18.60.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.18.1.3 GR1: "An ALIGNED clause causes the subject of
      *> the entry to be aligned on the first bit of the first
      *> available byte boundary." §2002:13.16.1.3 GR1 and
      *> §2023:13.18.1.4 GR1 say the same.
      *> The subject is a bit group. In R it follows one bit: it starts
      *> at the next byte, after seven filler bits, and R has two
      *> bytes. In S it follows eight bits: it already stands at a byte
      *> boundary, no byte is skipped, and S has two bytes. In P the
      *> group has no ALIGNED clause and continues the byte, so P has
      *> one byte.
      *> Fails if the clause is dropped for a group (R has one byte),
      *> or if the position always moves to the byte after the current
      *> one (S has three bytes).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGGR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  F PIC 1 USAGE BIT.
           05  BG GROUP-USAGE BIT ALIGNED.
               10  B1 PIC 1(2).
       01  S.
           05  F8 PIC 1(8) USAGE BIT.
           05  SG GROUP-USAGE BIT ALIGNED.
               10  S1 PIC 1(2).
       01  P.
           05  G PIC 1 USAGE BIT.
           05  PG GROUP-USAGE BIT.
               10  P1 PIC 1(2).
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION BYTE-LENGTH (R) = 2
               DISPLAY "ALIGNED GROUP 2 BYTES"
           ELSE
               DISPLAY "ALIGNED GROUP NOT 2 BYTES"
           END-IF
           IF FUNCTION BYTE-LENGTH (S) = 2
               DISPLAY "NO BYTE SKIPPED"
           ELSE
               DISPLAY "BYTE SKIPPED"
           END-IF
           IF FUNCTION BYTE-LENGTH (P) = 1
               DISPLAY "PLAIN GROUP 1 BYTE"
           ELSE
               DISPLAY "PLAIN GROUP NOT 1 BYTE"
           END-IF
           STOP RUN.
