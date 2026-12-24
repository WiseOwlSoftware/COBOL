      *>--- conformance-case
      *> id: 2002-RV-15_13_3-1
      *> rules: [2002-RV-15.13.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.13.3 1): "The returned value shall be the character
      *> in the alphanumeric program collating sequence having the
      *> ordinal position specified by argument-1." The first
      *> program's sequence is an alphabet of literals: C, A, B are
      *> positions 1, 2, 3. The second's is STANDARD-1, the ISO/IEC
      *> 646 set, where A, the character of value 65, has ordinal
      *> position 66 and 0, of value 48, has 49.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHRPOS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS LIT-SEQ.
       SPECIAL-NAMES.
           ALPHABET LIT-SEQ IS "C" "A" "B".
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION CHAR (1) = "C"
               DISPLAY "LITERALS 1 OK"
           ELSE
               DISPLAY "LITERALS 1 WRONG"
           END-IF
           IF FUNCTION CHAR (2) = "A"
               DISPLAY "LITERALS 2 OK"
           ELSE
               DISPLAY "LITERALS 2 WRONG"
           END-IF
           IF FUNCTION CHAR (3) = "B"
               DISPLAY "LITERALS 3 OK"
           ELSE
               DISPLAY "LITERALS 3 WRONG"
           END-IF
           CALL "CHRPOS2"
           STOP RUN.
       END PROGRAM CHRPOS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CHRPOS2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION CHAR (66) = "A"
               DISPLAY "STANDARD-1 66 OK"
           ELSE
               DISPLAY "STANDARD-1 66 WRONG"
           END-IF
           IF FUNCTION CHAR (49) = "0"
               DISPLAY "STANDARD-1 49 OK"
           ELSE
               DISPLAY "STANDARD-1 49 WRONG"
           END-IF
           EXIT PROGRAM.
       END PROGRAM CHRPOS2.
