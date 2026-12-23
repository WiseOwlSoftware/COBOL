      *>--- conformance-case
      *> id: pb8184_inspect_overpunched_sign
      *> rules: [GR-14.9.22.4-4, GR-14.9.22.4-17, 2014-GR-14.9.21.3-4,
      *>    2014-GR-14.9.21.3-17, 2002-GR-14.8.21.3-3,
      *>    2002-GR-14.8.21.3-16, 1985-GR-VI.6.18.4-3,
      *>    1985-GR-VI.6.18.4-15]
      *> accept: {from: 85}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A determination of WiseOwl COBOL (D-INS5): the sign of a signed
      *> item without SIGN SEPARATE is over-punched on its first or last
      *> digit (J, K, L = negative 1, 2, 3). INSPECT sees the plain digits
      *> and writes the retained sign over the digit it leaves there. A
      *> character that is not a digit in that position stands as the
      *> phrase wrote it, and the item then holds no sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8184O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-GROUP.
          05 T PIC S9(3) SIGN TRAILING.
       01 L-GROUP.
          05 L PIC S9(3) SIGN LEADING.
       01 K PIC 9(3).
       01 KX REDEFINES K PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           PERFORM SET-UP.
           INSPECT T REPLACING ALL "2" BY "Z".
           INSPECT L REPLACING ALL "2" BY "Z".
           DISPLAY "MIDDLE [" T-GROUP "] [" L-GROUP "]".
           INSPECT T REPLACING ALL "3" BY "1".
           INSPECT L REPLACING ALL "1" BY "3".
           DISPLAY "SIGNED DIGIT [" T-GROUP "] [" L-GROUP "]".
           PERFORM SET-UP.
           INSPECT T REPLACING ALL "3" BY "*".
           INSPECT L REPLACING ALL "1" BY "*".
           DISPLAY "AT THE SIGN [" T-GROUP "] [" L-GROUP "]".
           PERFORM SET-UP.
           INSPECT T CONVERTING "123" TO "ABC".
           INSPECT L CONVERTING "123" TO "ABC".
           DISPLAY "CONVERTING [" T-GROUP "] [" L-GROUP "]".
           PERFORM SET-UP.
           MOVE 0 TO K.
           INSPECT T TALLYING K FOR ALL "3" REPLACING ALL "1" BY "/".
           INSPECT L TALLYING K FOR ALL "1" REPLACING ALL "3" BY "/".
           DISPLAY "TALLYING " KX " [" T-GROUP "] [" L-GROUP "]".
           STOP RUN.
       SET-UP.
           MOVE -123 TO T.
           MOVE -123 TO L.
