      *>--- conformance-case
      *> id: move_low_value_to_numeric_receivers
      *> rules: [2002-GR-14.8.24.3-5, 2014-GR-14.9.24.3-7]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Table 18 of §2002:14.8.24.3 GR5 and §2014:14.9.24.3 GR7:
      *> HIGH-VALUE, LOW-VALUE and QUOTE are alphanumeric for a
      *> numeric receiving operand, and for a numeric-edited one
      *> alphanumeric "if usage is display" and national "if usage is
      *> national".
      *> The collating sequences of the program make the alphanumeric
      *> LOW-VALUE "5" and the national one N"7", so the moves store
      *> 555 where the constant is alphanumeric and 777 where it is
      *> national. HIGH-VALUE and QUOTE are no digits: their moves
      *> are valid, and are not executed.
      *> §2023:14.9.25.3 SR5 prohibits these moves.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVLOWN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE
               FOR ALPHANUMERIC IS ALF5
               FOR NATIONAL IS NAT7.
       SPECIAL-NAMES.
           ALPHABET ALF5 IS "5"
           ALPHABET NAT7 FOR NATIONAL IS N"7".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D9 PIC 9(3) VALUE 1.
       01 DED PIC ZZ9.
       01 N9 PIC 9(3) USAGE NATIONAL VALUE 1.
       01 NE PIC ZZ9 USAGE NATIONAL.
       01 FLG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE LOW-VALUE TO D9 DED N9 NE
           IF D9 = 555
               DISPLAY "NUMERIC DISPLAY: ALPHANUMERIC"
           ELSE
               DISPLAY "NUMERIC DISPLAY IS WRONG"
           END-IF
           DISPLAY "EDITED DISPLAY [" DED "]"
           IF N9 = 555
               DISPLAY "NUMERIC NATIONAL: ALPHANUMERIC"
           ELSE
               DISPLAY "NUMERIC NATIONAL IS WRONG"
           END-IF
           IF NE = N"777"
               DISPLAY "EDITED NATIONAL: NATIONAL"
           ELSE
               DISPLAY "EDITED NATIONAL IS WRONG"
           END-IF
           IF FLG = "Y"
               MOVE HIGH-VALUE TO D9 DED N9 NE
               MOVE QUOTE TO D9 DED N9 NE
           END-IF
           STOP RUN.
