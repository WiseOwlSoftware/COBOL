      *>--- conformance-case
      *> id: g85_bf02_03
      *> rules: [1985-GR-VI.6.25.4-2, 1985-GR-VI.6.25.4-3,
      *>    1985-GR-VI.6.25.4-4, 1985-GR-VI.6.25.4-8,
      *>    1985-FMT-VI.6.25.2, FMT-14.9.43.2, 2002-FMT-14.8.39.1,
      *>    2002-GR-14.8.39.3-3, 2014-GR-14.9.39.3-3, GR-14.9.43.4-3,
      *>    2002-GR-14.8.39.3-1, 2014-GR-14.9.39.3-1, GR-14.9.43.4-1,
      *>    1985-SR-VI.6.25.3-1, GR-14.9.43.4-7, GR-14.9.43.4-2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.25.4 GR2 - SIZE moves the complete sending item (S1);
      *> literal-2 (S2) and identifier-2 (S3, two characters) delimit the
      *> move; a figurative constant delimiter is ONE character (S4: SPACE
      *> stops at the first space, ZERO at the first '0').
      *> §1985:VI.6.25.4 GR3 - a figurative constant as literal-1 is one
      *> DISPLAY character (S5).
      *> §1985:VI.6.25.4 GR4 - a: no space filling (every line keeps the
      *> '*' fill); b: transfer stops at the delimiter, which is not
      *> transferred (S2, S3, S4) or at the end of the receiver (S6B);
      *> c: SIZE transfers until the receiver ends (S6A); the senders are
      *> processed in order (S2, S4, S5).
      *> §1985:VI.6.25.4 GR8 - only the positions referenced change: the
      *> '*' tails and, with POINTER, the positions before and after the
      *> transferred ones (S7).
      *> §1985:VI.6.25.4 GR2, GR4b - "until the character(s) specified by
      *> literal-2, or by the content of the data item referenced by
      *> identifier-2, are encountered": the A of ABACAD at 1 and 3
      *> only begins the delimiter AD, which stands at 5; ABAC moves
      *> (S8 identifier-2, S9 literal-2). Fails if the transfer stops at
      *> the first character of the delimiter, which gives nothing.
      *> §1985:VI.6.25.4 GR2, §2023:14.9.43.4 GR1 - SIZE moves "the content
      *> of the complete data item": the three spaces at the end of WS-SP
      *> too, so the "|" stands at 9 (S10). Fails if they are left out.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0203.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-R     PIC X(12).
       01  WS-R4    PIC X(4).
       01  WS-SZ    PIC X(5) VALUE "AB CD".
       01  WS-SP    PIC X(8) VALUE "AB CD".
       01  WS-ZD    PIC X(7) VALUE "1203004".
       01  WS-DL    PIC XX VALUE "CD".
       01  WS-SRC2  PIC X(6) VALUE "ABCDEF".
       01  WS-AD    PIC XX VALUE "AD".
       01  WS-P     PIC 99.
       01  WS-P-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ALL "*" TO WS-R.
           STRING WS-SZ DELIMITED BY SIZE INTO WS-R.
           DISPLAY "S1 [" WS-R "]".
           MOVE ALL "*" TO WS-R.
           STRING "XY/Z" DELIMITED BY "/"
                  "QR" DELIMITED BY SIZE INTO WS-R.
           DISPLAY "S2 [" WS-R "]".
           MOVE ALL "*" TO WS-R.
           STRING WS-SRC2 DELIMITED BY WS-DL INTO WS-R.
           DISPLAY "S3 [" WS-R "]".
           MOVE ALL "*" TO WS-R.
           STRING WS-SP DELIMITED BY SPACE
                  "|" DELIMITED BY SIZE
                  WS-ZD DELIMITED BY ZERO INTO WS-R.
           DISPLAY "S4 [" WS-R "]".
           MOVE ALL "*" TO WS-R.
           STRING "A" SPACE "B" QUOTE "C" ZERO "D"
                  DELIMITED BY SIZE INTO WS-R.
           DISPLAY "S5 [" WS-R "]".
           MOVE ALL "*" TO WS-R4.
           STRING WS-SRC2 DELIMITED BY SIZE INTO WS-R4.
           DISPLAY "S6A [" WS-R4 "]".
           MOVE ALL "*" TO WS-R4.
           STRING "WX" DELIMITED BY "/"
                  WS-SRC2 DELIMITED BY "Z" INTO WS-R4.
           DISPLAY "S6B [" WS-R4 "]".
           MOVE "1234567890AB" TO WS-R.
           MOVE 3 TO WS-P.
           STRING "XY" DELIMITED BY SIZE INTO WS-R WITH POINTER WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "S7 [" WS-R "] " WS-P-E.
           MOVE ALL "*" TO WS-R.
           STRING "ABACAD" DELIMITED BY WS-AD INTO WS-R.
           DISPLAY "S8 [" WS-R "]".
           MOVE ALL "*" TO WS-R.
           STRING "ABACAD" DELIMITED BY "AD" INTO WS-R.
           DISPLAY "S9 [" WS-R "]".
           MOVE ALL "*" TO WS-R.
           STRING WS-SP "|" DELIMITED BY SIZE INTO WS-R.
           DISPLAY "S10 [" WS-R "]".
           STOP RUN.
