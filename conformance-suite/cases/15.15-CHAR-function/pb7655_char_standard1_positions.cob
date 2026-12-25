      *>--- conformance-case
      *> id: pb7655_char_standard1_positions
      *> rules: [AR-15.15.3-2, GR-12.3.7.4-7, GR-12.3.7.4-8,
      *>    2014-AR-15.14.2-2, 2014-FMT-15.14.1, 2014-GR-12.3.6.3-8]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> kb/Work PB7655 - CHAR and HIGH-VALUE under a STANDARD-1 program
      *> collating sequence. §2023:12.3.7.4 GR7c: "The collating
      *> sequence referenced by both the STANDARD-1 and STANDARD-2
      *> phrases shall be as defined by the order in which characters
      *> appear in ISO/IEC 646", whose International Reference Version
      *> has 128 characters, so the sequence has 128 positions.
      *> §2023:15.15.3 AR2: "The value of argument-1 shall be greater
      *> than zero and less than or equal to the number of positions in
      *> the alphanumeric program collating sequence", and an argument
      *> that breaks it sets EC-ARGUMENT-FUNCTION (§2023:15.3).
      *> §2023:12.3.7.4 GR8: "The character that has the highest ordinal
      *> position in the program collating sequence is associated with
      *> the figurative constant HIGH-VALUE", the character at position
      *> 128. Expected:
      *>   A CHAR(128) runs, and ORD of it is 128
      *>   B CHAR(129) and C CHAR(200) raise EC-ARGUMENT-FUNCTION (the
      *>     declarative runs); a CHAR bounded by the native set's
      *>     positions instead raises nothing
      *>   D ORD(HIGH-VALUE) is 128, and HIGH-VALUE is CHAR(128)
      *>   E ORD(LOW-VALUE) is 1
      *> The 2002 twin is pb7655_char_standard1_positions_2002.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7655B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD1.
       SPECIAL-NAMES.
           ALPHABET STD1 IS STANDARD-1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC 9(3).
       01 WS-C PIC X.
       01 WS-N PIC 9(3).
       01 WS-E PIC ZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       ARG-ERR-P.
           DISPLAY "ARG-ERROR".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 128 TO WS-B
           MOVE FUNCTION CHAR(WS-B) TO WS-C
           MOVE FUNCTION ORD(WS-C) TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY "A " WS-E
           MOVE 129 TO WS-B
           DISPLAY "B"
           MOVE FUNCTION CHAR(WS-B) TO WS-C
           DISPLAY "AFTER-B"
           MOVE 200 TO WS-B
           DISPLAY "C"
           MOVE FUNCTION CHAR(WS-B) TO WS-C
           DISPLAY "AFTER-C"
           MOVE HIGH-VALUE TO WS-C
           MOVE FUNCTION ORD(WS-C) TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY "D " WS-E
           IF WS-C = FUNCTION CHAR(128)
               DISPLAY "D HIGH-VALUE IS CHAR(128)"
           ELSE
               DISPLAY "D HIGH-VALUE IS NOT CHAR(128)"
           END-IF
           MOVE LOW-VALUE TO WS-C
           MOVE FUNCTION ORD(WS-C) TO WS-N
           MOVE WS-N TO WS-E
           DISPLAY "E " WS-E
           STOP RUN.
