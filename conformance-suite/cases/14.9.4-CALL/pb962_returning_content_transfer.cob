*>--- conformance-case
*> id: pb962_returning_content_transfer
*> rules: [GR-14.9.4.4-4, 2014-GR-14.9.4.3-4]
*> accept: [2002, 2014]
*> requires: [2002-B.3-6, 2014-A.3-17]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB962 - A RETURNING ITEM DELIVERS ITS CONTENT, NOT A RE-PARSED VALUE.
      *>
      *> §2002:14.5.5: "The result of the execution of a program, function, or method that specifies a RETURNING phrase
      *> in its procedure division header, is the content of the data item referenced by that RETURNING phrase", and "the
      *> result is placed in the data item referenced by that RETURNING phrase of that activating statement".
      *> §2002:14.7.2.2: the receiving operand "shall have the same BLANK WHEN ZERO, JUSTIFIED, PICTURE, USAGE, and SIGN
      *> clauses" - every pair below is identically described, so each delivery is a content transfer under ONE
      *> description. Numeric receivers are shown through numeric-edited or unsigned integer DISPLAY items, whose
      *> pictures fix the output.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   D1 - P962S's returning item holds three SPACES (written through its REDEFINES). They are its content, and the
      *>        redefined receiver RSP takes them as they stand: its character view RSPX shows three spaces.
      *>   D2 - P962N returns -12.5 in PIC S9(3)V9. The receiver RIM is redefined (RIMX), so it is held as its character
      *>        image; its value is -12.5, edited by -999.9 as -012.5. A delivery that dropped the sign shows  012.5.
      *>   D3 - the same result into a receiver of the same description that is not redefined: -012.5 (the control).
      *>   D4 - P962P returns 12345 in PIC 9(5) PACKED-DECIMAL whose storage is redefined in the callee; the receiver RP
      *>        has the same description and receives the same value, 12345.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RSP PIC 9(3) VALUE 999.
       01 RSPX REDEFINES RSP PIC X(3).
       01 RIM PIC S9(3)V9 VALUE 999.
       01 RIMX REDEFINES RIM PIC X(4).
       01 RN PIC S9(3)V9 VALUE 999.
       01 RP PIC 9(5) PACKED-DECIMAL VALUE 1.
       01 ED PIC -999.9.
       01 EP PIC 9(5).
       01  EP-E PIC ZZZZ9.
       PROCEDURE DIVISION.
           CALL "P962S" RETURNING RSP
           DISPLAY "D1 [" RSPX "]"
           CALL "P962N" RETURNING RIM
           MOVE RIM TO ED
           DISPLAY "D2 [" ED "]"
           CALL "P962N" RETURNING RN
           MOVE RN TO ED
           DISPLAY "D3 [" ED "]"
           CALL "P962P" RETURNING RP
           MOVE RP TO EP
           MOVE EP TO EP-E
           DISPLAY "D4 [" EP-E "]"
           STOP RUN.
       END PROGRAM P962M.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(3).
       01 RX REDEFINES R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE SPACES TO RX
           GOBACK.
       END PROGRAM P962S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC S9(3)V9.
       PROCEDURE DIVISION RETURNING R.
           MOVE -12.5 TO R
           GOBACK.
       END PROGRAM P962N.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. P962P.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(5) PACKED-DECIMAL.
       01 RX REDEFINES R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE 12345 TO R
           GOBACK.
       END PROGRAM P962P.
