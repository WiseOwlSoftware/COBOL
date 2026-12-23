      *>--- conformance-case
      *> id: w85_pb7035_segment_number_range_and_declaratives
      *> rules: [1985-SR-XVI.3.2.3-1, 1985-SR-XVI.3.2.3-3]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> 85-only witness (kb/Work PB7035): the segment-numbers at the
      *> ends of the legal ranges. §1985:XVI.3.2.3 SR1 "The
      *> segment-number must be an integer ranging in value from 0
      *> through 99." and SR3 "Sections in the declaratives must
      *> contain segment-numbers less than 50." The sections here
      *> carry the numbers 0, 49 (a declarative, the largest legal
      *> one), 50 and 99; the declarative DEC-SEC is never
      *> triggered, so only the main sections write.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7035N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "P7035NF1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DEC-SEC SECTION 49.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       DEC-1.
           DISPLAY "DECLARATIVE NOT TAKEN".
       END DECLARATIVES.
       MAIN-SEC SECTION 0.
       M-1.
           DISPLAY "SEGMENT 0".
           GO TO S50-1.
       S50-SEC SECTION 50.
       S50-1.
           DISPLAY "SEGMENT 50".
           GO TO S99-1.
       S99-SEC SECTION 99.
       S99-1.
           DISPLAY "SEGMENT 99".
           STOP RUN.
