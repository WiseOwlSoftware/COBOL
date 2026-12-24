      *>--- conformance-case
      *> id: suite14_comparison_intermediate_rounding
      *> rules: [2014-GR-8.8.4.1.1.3-p5, GR-8.8.4.2.4-p4]
      *> accept: {from: 2014}
      *> requires: [A.3-3, A.3-10]
      *> source-format: fixed
      *>---
      *> §2014:8.8.4.1.1.3 (§2023:8.8.4.2.4): "When standard-decimal
      *> arithmetic is in effect, the form of rounding used in the
      *> operation shall be as specified in" the INTERMEDIATE ROUNDING
      *> clause.
      *> 1 + 5.0E-34 needs 35 digits and is midway between 1 and the
      *> next value of 34 digits. NEAREST-AWAY-FROM-ZERO takes the next
      *> value, which is not equal to 1; NEAREST-EVEN and TRUNCATION
      *> take 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4F42FDB.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "AW4F42FDB"
           CALL "EW4F42FDB"
           CALL "TW4F42FDB"
           STOP RUN.
       END PROGRAM W4F42FDB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AW4F42FDB.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF ONE + 5.0E-34 = ONE
               DISPLAY "AWAY EQUAL"
           ELSE
               DISPLAY "AWAY NOT EQUAL"
           END-IF
           GOBACK.
       END PROGRAM AW4F42FDB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EW4F42FDB.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF ONE + 5.0E-34 = ONE
               DISPLAY "EVEN EQUAL"
           ELSE
               DISPLAY "EVEN NOT EQUAL"
           END-IF
           GOBACK.
       END PROGRAM EW4F42FDB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TW4F42FDB.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ONE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           IF ONE + 5.0E-34 = ONE
               DISPLAY "TRUNCATION EQUAL"
           ELSE
               DISPLAY "TRUNCATION NOT EQUAL"
           END-IF
           GOBACK.
       END PROGRAM TW4F42FDB.
