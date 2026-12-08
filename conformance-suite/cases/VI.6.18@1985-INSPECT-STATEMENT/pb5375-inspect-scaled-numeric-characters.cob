      *>--- conformance-case
      *> id: pb5375-inspect-scaled-numeric-characters
      *> rules: [1985-GR-VI.6.18.4-3, 1985-GR-VI.5.9.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB5375. §1985:VI.6.18.4 GR3b: an unsigned numeric data
      *> item "is inspected as though it had been redefined as
      *> alphanumeric", and §1985:VI.5.9.4 GR8 says of the PICTURE symbol
      *> P that "the scaling position character 'P' is not counted in the
      *> size of the data item", so the item holds only the characters
      *> its 9s describe. A9 is PIC 9PP holding 500: one character, "5",
      *> so it holds no zero, TALLYING FOR CHARACTERS counts 1 and
      *> REPLACING ALL "5" BY "7" leaves the group of A9 and the four
      *> characters after it five characters long. V9 is PIC VPP9 holding
      *> .007: the one character "7". A signed item (S9 is S9PP holding
      *> -500) is inspected as an unsigned numeric item of the same
      *> length (GR3c), so its CHARACTERS also count 1. The group G holds
      *> A9 and "ABCD", and is five characters long before and after.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5375A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A9 PIC 9PP VALUE 500.
           05  AX PIC X(4) VALUE "ABCD".
       01  V9 PIC VPP9 VALUE .007.
       01  S9 PIC S9PP VALUE -500.
       01  T1 PIC 99 VALUE 0.
       01  T2 PIC 99 VALUE 0.
       01  T3 PIC 99 VALUE 0.
       01  T4 PIC 99 VALUE 0.
       01  T5 PIC 99 VALUE 0.
       01  TZ PIC 99 VALUE 0.
       01  T1-E PIC Z9.
       01  T2-E PIC Z9.
       01  T3-E PIC Z9.
       01  T4-E PIC Z9.
       01  T5-E PIC Z9.
       01  TZ-E PIC Z9.
       01  V9-E PIC .999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT A9 TALLYING T1 FOR ALL "0".
           INSPECT A9 TALLYING T2 FOR CHARACTERS.
           INSPECT V9 TALLYING T3 FOR ALL "0".
           INSPECT V9 TALLYING T4 FOR CHARACTERS.
           INSPECT S9 TALLYING T5 FOR CHARACTERS.
           INSPECT AX TALLYING TZ FOR ALL "5".
           MOVE T1 TO T1-E
           MOVE T2 TO T2-E
           MOVE T3 TO T3-E
           MOVE T4 TO T4-E
           MOVE T5 TO T5-E
           MOVE TZ TO TZ-E
           DISPLAY "TALLY " T1-E " " T2-E " " T3-E " " T4-E " " T5-E " "
               TZ-E.
           DISPLAY "BEFORE [" G "]".
           INSPECT G TALLYING TZ FOR ALL "0".
           INSPECT A9 REPLACING ALL "5" BY "7".
           MOVE TZ TO TZ-E
           DISPLAY "AFTER [" G "] " TZ-E.
           INSPECT V9 REPLACING ALL "7" BY "8".
           MOVE V9 TO V9-E
           DISPLAY "V9 " V9-E.
           STOP RUN.
