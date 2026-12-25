      *>--- conformance-case
      *> id: GR-14_9_22_4-22
      *> rules: [GR-14.9.22.4-22, 2014-GR-14.9.21.3-22,
      *>    2002-GR-14.8.21.3-21]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.22.4 GR22 (INSPECT statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The last leg has a figurative constant for the characters of
      *> WS-FROM: "the size of the figurative constant is equal to the
      *> size of literal-4 or the size of the data item referenced by
      *> identifier-6". SPACE is two spaces, so P and S both change;
      *> a SPACE of one character leaves the S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPCNV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATA PIC X(8) VALUE "AABBCCDD".
       01 WS-TWO  PIC X(7) VALUE "CABBAGE".
       01 WS-THR  PIC X(6) VALUE "PEARLS".
       01 WS-FROM PIC X(2) VALUE "PS".
       01 WS-TO   PIC X(2) VALUE "12".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-DATA CONVERTING "ABC" TO "XYZ"
           DISPLAY WS-DATA
           INSPECT WS-TWO CONVERTING "ABC" TO ZERO
           DISPLAY WS-TWO
           INSPECT WS-THR CONVERTING WS-FROM TO WS-TO
           DISPLAY WS-THR
           MOVE "PEARLS" TO WS-THR
           INSPECT WS-THR CONVERTING WS-FROM TO SPACE
           DISPLAY "[" WS-THR "]"
           STOP RUN.
