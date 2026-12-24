      *>--- conformance-case
      *> id: SR-14_9_43_3-2
      *> rules: [GR-14.9.43.4-2, SR-14.9.43.3-2, 2014-SR-14.9.39.2-2,
      *>     2014-GR-14.9.39.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Fails if a figurative constant stands for more than one
      *> character, or the delimiter is not one space.
      *> §2023:14.9.43.4 GR2: SPACE and ZERO are one character each as
      *> literal-1, and SPACE as literal-2 delimits at one space. Fails
      *> if a figurative constant fills the receiver or is not the
      *> delimiter.
      *> §2023:14.9.43.3 SR2 (STRING statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRFIG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT PIC X(10) VALUE ALL "*".
       01 WS-PTR PIC 99 VALUE 1.
       01 WS-TWO PIC X(6) VALUE ALL "-".
       01  WS-PTR-E PIC Z9.
       PROCEDURE DIVISION.
           STRING SPACE DELIMITED BY SIZE
                  "AB" DELIMITED BY SIZE
                  ZERO DELIMITED BY SIZE
               INTO WS-OUT WITH POINTER WS-PTR
           END-STRING
           DISPLAY "[" WS-OUT "]"
           MOVE WS-PTR TO WS-PTR-E
           DISPLAY WS-PTR-E
           STRING "HI THERE" DELIMITED BY SPACE
               INTO WS-TWO
           END-STRING
           DISPLAY "[" WS-TWO "]"
           STOP RUN.
