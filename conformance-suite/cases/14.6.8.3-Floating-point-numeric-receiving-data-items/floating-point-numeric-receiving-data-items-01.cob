      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1110_float_short_every_landing
      *> rules: [GR-14.6.8.3-1, DOC-A.1-81]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> PB1110 - ISO 14.6.8.3 rule 1: the content of a FLOAT-SHORT
      *>   receiving operand "is set to the algebraic value of the
      *>   sending operand"; WiseOwl COBOL's determination (CONFORMANCE
      *>   DOC-A.1-81) is ONE correctly rounded conversion into the
      *>   receiver's own binary32 format, whatever statement lands it.
      *> cite.py --check 14.6.8.3 "the content of the receiving
      *>   operand is set to the algebraic value of the sending
      *>   operand" -> OK  14.6.8.3 1)
      *> Derivation: the binary32 neighbours of 1 are 1 and 1 + 2**-23 =
      *>   1.00000011920928955078125; their midpoint is 1 + 2**-24 =
      *>   1.000000059604644775390625. The algebraic value
      *>   1.0000000596046448 is ABOVE that midpoint by 2.5E-17 (less
      *>   than half a binary64 ulp, so a binary64 detour lands ON the
      *>   midpoint and ties down to 1): the single conversion is
      *>   1 + 2**-23. ONE + TINY below is the same value as a COMPUTE
      *>   or ADD ROUNDED result (nearest, so the mode cannot matter).
      *> Every landing below must store 1 + 2**-23: MOVE from a fixed,
      *>   packed, binary, edited and national sender; COMPUTE and ADD
      *>   ROUNDED; INITIALIZE REPLACING; the VALUE clause; COMP-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1110L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FS USAGE FLOAT-SHORT.
       01 C1 USAGE COMP-1.
       01 FV USAGE FLOAT-SHORT VALUE 1.0000000596046448.
       01 R PIC 9V9(23).
       01 SRC-DISP PIC 9V9(16) VALUE 1.0000000596046448.
       01 SRC-PACK PIC 9V9(16) COMP-3 VALUE 1.0000000596046448.
       01 SRC-BIN PIC 9V9(16) COMP VALUE 1.0000000596046448.
       01 SRC-EDIT PIC 9.9(16) VALUE "1.0000000596046448".
       01 SRC-NAT PIC 9V9(16) USAGE NATIONAL VALUE 1.0000000596046448.
       01 ONE PIC 9V9(16) VALUE 1.
       01 TINY PIC 9V9(16) VALUE 0.0000000596046448.
       PROCEDURE DIVISION.
           MOVE FV TO R
           DISPLAY "VALUE   " R
           MOVE SRC-DISP TO FS
           MOVE FS TO R
           DISPLAY "DISPLAY " R
           MOVE SRC-PACK TO FS
           MOVE FS TO R
           DISPLAY "PACKED  " R
           MOVE SRC-BIN TO FS
           MOVE FS TO R
           DISPLAY "BINARY  " R
           MOVE SRC-EDIT TO FS
           MOVE FS TO R
           DISPLAY "EDITED  " R
           MOVE SRC-NAT TO FS
           MOVE FS TO R
           DISPLAY "NATIONAL" R
           MOVE SRC-DISP TO C1
           MOVE C1 TO R
           DISPLAY "COMP-1  " R
           COMPUTE FS ROUNDED = SRC-DISP
           MOVE FS TO R
           DISPLAY "COMPUTE " R
           COMPUTE FS ROUNDED = ONE + TINY
           MOVE FS TO R
           DISPLAY "COMPSUM " R
           ADD TINY TO ONE GIVING FS ROUNDED
           MOVE FS TO R
           DISPLAY "ADDGIV  " R
           INITIALIZE FS REPLACING NUMERIC BY 1.0000000596046448
           MOVE FS TO R
           DISPLAY "INITREPL" R
           GOBACK.
       END PROGRAM PB1110L.
      *>--- test
      *> id: pb1110_binary32_receiver_single_rounding
      *> rules: [GR-14.6.8.3-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> PB1110 - ISO 14.6.8.3 rule 2: a binary32 receiver takes the
      *>   algebraic value "converted and transferred ... in a manner
      *>   consistent with the specifications of ISO/IEC 60559:2020" -
      *>   ONE correctly rounded conversion, never binary64 first.
      *> cite.py --check 14.6.8.3 "in a manner consistent with the
      *>   specifications of ISO/IEC 60559:2020" -> OK  14.6.8.3 2)
      *> Derivation: the binary32 neighbours of 1 are 1 and 1 + 2**-23 =
      *>   1.00000011920928955078125, and their midpoint is 1 + 2**-24 =
      *>   1.000000059604644775390625. 1.0000000596046448 is ABOVE that
      *>   midpoint by 2.5E-17 (less than half a binary64 ulp, so a
      *>   binary64 detour lands ON the midpoint and ties down to 1):
      *>   the single conversion is 1 + 2**-23. 1.0000000596046447 is
      *>   below the midpoint: 1. The exact midpoint ties to even: 1.
      *>   Negative values mirror.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1110.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B32 USAGE FLOAT-BINARY-32.
       01 FS USAGE FLOAT-SHORT.
       01 C1 USAGE COMP-1.
       01 R PIC 9V9(23).
       01 RN PIC S9V9(23) SIGN IS LEADING SEPARATE.
       01 ABOVE PIC 9V9(16) VALUE 1.0000000596046448.
       01 BELOW PIC 9V9(16) VALUE 1.0000000596046447.
       01 TIE PIC 9V9(24) VALUE 1.000000059604644775390625.
       01 NEG PIC S9V9(16) VALUE -1.0000000596046448.
       PROCEDURE DIVISION.
           MOVE 1.0000000596046448 TO B32
           MOVE B32 TO R
           DISPLAY "LITERAL " R
           MOVE ABOVE TO B32
           MOVE B32 TO R
           DISPLAY "ABOVE   " R
           MOVE ABOVE TO FS
           MOVE FS TO R
           DISPLAY "SHORT   " R
           MOVE ABOVE TO C1
           MOVE C1 TO R
           DISPLAY "COMP-1  " R
           MOVE 1.0000000596046448E0 TO B32
           MOVE B32 TO R
           DISPLAY "FLOATLIT" R
           MOVE BELOW TO B32
           MOVE B32 TO R
           DISPLAY "BELOW   " R
           MOVE TIE TO B32
           MOVE B32 TO R
           DISPLAY "TIE     " R
           MOVE NEG TO B32
           MOVE B32 TO RN
           DISPLAY "NEGATIVE" RN
           GOBACK.
       END PROGRAM PB1110.
