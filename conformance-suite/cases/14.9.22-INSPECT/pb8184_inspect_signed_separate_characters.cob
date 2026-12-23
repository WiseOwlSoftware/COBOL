      *>--- conformance-case
      *> id: pb8184_inspect_signed_separate_characters
      *> rules: [GR-14.9.22.4-4, GR-14.9.22.4-17, 2014-GR-14.9.21.3-4,
      *>    2014-GR-14.9.21.3-17, 2002-GR-14.8.21.3-3,
      *>    2002-GR-14.8.21.3-16, 1985-GR-VI.6.18.4-3,
      *>    1985-GR-VI.6.18.4-15]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A signed numeric item is inspected as an unsigned item "excluding
      *> any separate sign position", that item as though redefined as
      *> alphanumeric, and "the original value of the sign is retained"
      *> (1985:VI.6.18.4 GR3 c, 2002:14.8.21.3 GR3 d, 2014:14.9.21.3 GR4 d,
      *> 2023:14.9.22.4 GR4 d). Each occurrence matched "is replaced by
      *> literal-3" (1985 GR15, 2002 GR16, 2014 and 2023 GR17), digit or
      *> not, in its own position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8184S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-GROUP.
          05 T PIC S9(3) SIGN TRAILING SEPARATE.
       01 L-GROUP.
          05 L PIC S9(3) SIGN LEADING SEPARATE.
       01 K PIC 9(3).
       01 KX REDEFINES K PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           PERFORM SET-UP.
           INSPECT T REPLACING ALL "2" BY "Z".
           INSPECT L REPLACING ALL "2" BY "Z".
           DISPLAY "MIDDLE [" T-GROUP "] [" L-GROUP "]".
           INSPECT T REPLACING ALL "Z" BY "4".
           INSPECT L REPLACING ALL "Z" BY "4".
           DISPLAY "BACK [" T-GROUP "] [" L-GROUP "]".
           IF T = -143 AND L = -143 DISPLAY "NUMERIC AGAIN".
           PERFORM SET-UP.
           INSPECT T REPLACING FIRST "3" BY "*" LEADING "1" BY SPACE.
           INSPECT L REPLACING FIRST "3" BY "*" LEADING "1" BY SPACE.
           DISPLAY "ENDS [" T-GROUP "] [" L-GROUP "]".
           PERFORM SET-UP.
           INSPECT T REPLACING CHARACTERS BY "-" AFTER INITIAL "1".
           INSPECT L REPLACING CHARACTERS BY "+" BEFORE INITIAL "3".
           DISPLAY "CHARACTERS [" T-GROUP "] [" L-GROUP "]".
           PERFORM SET-UP.
           INSPECT T CONVERTING "321" TO "ABC".
           INSPECT L CONVERTING "321" TO "ABC".
           DISPLAY "CONVERTING [" T-GROUP "] [" L-GROUP "]".
           PERFORM SET-UP.
           MOVE 0 TO K.
           INSPECT T TALLYING K FOR CHARACTERS
               REPLACING ALL "3" BY "/".
           INSPECT L TALLYING K FOR CHARACTERS
               REPLACING ALL "1" BY "/".
           DISPLAY "TALLYING " KX " [" T-GROUP "] [" L-GROUP "]".
           MOVE 45 TO T.
           MOVE 45 TO L.
           INSPECT T REPLACING LEADING "0" BY SPACE.
           INSPECT L REPLACING LEADING "0" BY SPACE.
           DISPLAY "POSITIVE [" T-GROUP "] [" L-GROUP "]".
           STOP RUN.
       SET-UP.
           MOVE -123 TO T.
           MOVE -123 TO L.
