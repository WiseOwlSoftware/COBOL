      *>--- conformance-case
      *> id: implicit_attributes_2023
      *> rules: [GR-13.3-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.3: an implicit attribute is treated as if it had been
      *> specified explicitly: an omitted USAGE behaves as USAGE
      *> DISPLAY. The DISPLAY lines of its .out are what that requires.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IMPLATTRX3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-IMPLICIT.
          05 A-NUM PIC 9(3) VALUE 123.
          05 B-ALP PIC X(3) VALUE "ABC".
       01 G-EXPLICIT.
          05 C-NUM PIC 9(3) USAGE DISPLAY VALUE 123.
          05 D-ALP PIC X(3) USAGE DISPLAY VALUE "ABC".
       01 LEN-OUT PIC 99.
       01  LEN-OUT-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY G-IMPLICIT
           MOVE FUNCTION LENGTH(G-IMPLICIT) TO LEN-OUT
           MOVE LEN-OUT TO LEN-OUT-E
           DISPLAY LEN-OUT-E
           IF G-IMPLICIT = G-EXPLICIT
              DISPLAY "SAME"
           ELSE
              DISPLAY "DIFFERENT"
           END-IF
           STOP RUN.
