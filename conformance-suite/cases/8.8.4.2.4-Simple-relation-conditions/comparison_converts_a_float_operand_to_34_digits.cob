      *>--- conformance-case
      *> id: comparison_converts_a_float_operand_to_34_digits
      *> rules: [GR-8.8.4.2.4-p4, 2014-GR-8.8.4.1.1.3-p5]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-3, A.3-10, A.3-14, A.3-17]
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.4 (§2014:8.8.4.1.1.3): in standard-decimal
      *> arithmetic "The comparison is performed as if each operand not
      *> already in the format of a standard-decimal intermediate data
      *> item had been converted to that form", rounded as the
      *> INTERMEDIATE ROUNDING clause says.
      *> F gets 2 ** -50 by halving 1 fifty times; each value is a
      *> power of 2, which binary64 holds exactly, and the nearest
      *> value to its quotient. 2 ** -50 is
      *> 8.8817841970012523233890533447265625E-16, of 35 digits. The
      *> intermediate item holds 34: TRUNCATION gives a last digit 2
      *> and NEAREST-AWAY-FROM-ZERO a 3.
      *> An exact comparison finds F unequal to both literals; a
      *> comparison in binary64 finds it equal to both. The last
      *> relation of C8CONVT has F as its second operand: it fails if
      *> only the first operand is converted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8CONV.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C8CONVT"
           CALL "C8CONVA"
           STOP RUN.
       END PROGRAM C8CONV.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8CONVT.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO F
           PERFORM 50 TIMES
             COMPUTE F ROUNDED MODE NEAREST-EVEN = F / 2
           END-PERFORM
           IF F = 8.881784197001252323389053344726562E-16
             DISPLAY "TRUNCATION DIGIT 2" END-IF
           IF F = 8.881784197001252323389053344726563E-16
             DISPLAY "TRUNCATION DIGIT 3" END-IF
           IF 8.881784197001252323389053344726562E-16 = F
             DISPLAY "TRUNCATION DIGIT 2, F SECOND" END-IF
           GOBACK.
       END PROGRAM C8CONVT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8CONVA.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F USAGE FLOAT-BINARY-64.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO F
           PERFORM 50 TIMES
             COMPUTE F ROUNDED MODE NEAREST-EVEN = F / 2
           END-PERFORM
           IF F = 8.881784197001252323389053344726562E-16
             DISPLAY "AWAY DIGIT 2" END-IF
           IF F = 8.881784197001252323389053344726563E-16
             DISPLAY "AWAY DIGIT 3" END-IF
           GOBACK.
       END PROGRAM C8CONVA.
