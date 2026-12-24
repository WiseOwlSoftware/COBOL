      *>--- conformance-case
      *> id: 2014-GR-8_8_1_3_1_3_2-p1
      *> rules: [2014-GR-8.8.1.3.1.3.2-p1, 2014-GR-11.9.9.2-2,
      *>    2014-GR-8.8.1.3.1-1,
      *>    2014-GR-8.8.1.3.1.3.2-2, 2014-GR-8.8.1.3.1.3.2-1]
      *> accept: [2014]
      *> requires: [A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2014:8.8.1.3.1.3.2 p1: "If INTERMEDIATE ROUNDING IS
      *> NEAREST-EVEN is specified, a standard intermediate data item
      *> shall be rounded to 31 digits in the situations listed below,
      *> and the rounding shall occur as described for the NEAREST-EVEN
      *> clause of the ROUNDED phrase."
      *> The sum of a 31-digit integer and .5 needs 32 digits. Rounded
      *> to 31 it is the even neighbor: ...002.5 gives ...002 and
      *> ...003.5 gives ...004. The three situations are a comparison
      *> (GR1), the argument of a function that has no equivalent
      *> arithmetic expression (GR2) and a move to a
      *> resultant-identifier without ROUNDED (GR3). The numbers are
      *> shown through a numeric-edited item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STEVN2.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(31) VALUE 1000000000000000000000000000002.
       01 B PIC 9(31) VALUE 1000000000000000000000000000003.
       01 C PIC 9(31) VALUE 1000000000000000000000000000004.
       01 R PIC 9(31) VALUE 0.
       01 R-ED PIC Z(30)9.
       PROCEDURE DIVISION.
           IF A + .5 = A DISPLAY "CMP2 EQ" ELSE DISPLAY "CMP2 NE".
           IF B + .5 = C DISPLAY "CMP3 EQ" ELSE DISPLAY "CMP3 NE".
           COMPUTE R = FUNCTION INTEGER (A + .5)
           MOVE R TO R-ED
           DISPLAY "ARG2 " R-ED
           COMPUTE R = FUNCTION INTEGER (B + .5)
           MOVE R TO R-ED
           DISPLAY "ARG3 " R-ED
           COMPUTE R = A + .5
           MOVE R TO R-ED
           DISPLAY "MOV2 " R-ED
           COMPUTE R = B + .5
           MOVE R TO R-ED
           DISPLAY "MOV3 " R-ED
           STOP RUN.
