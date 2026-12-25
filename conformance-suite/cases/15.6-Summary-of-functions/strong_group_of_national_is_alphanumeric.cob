      *>--- conformance-case
      *> id: strong_group_of_national_is_alphanumeric
      *> rules: [RV-15.6-p5, 2002-RV-15.5-p5, 2014-RV-15.6-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 p5 (RV-15.6-p5): "Anum in the
      *> arguments column includes strongly-typed group items. When the
      *> type of the argument determines the type of the function, the
      *> function is an alphanumeric function when any of the arguments
      *> is strongly-typed, even when all the arguments of the function
      *> are of the same type."
      *> A strongly typed group of national members is an alphanumeric
      *> argument: UPPER-CASE and REVERSE of it have as many positions
      *> as the group has bytes, not national positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-PAIR TYPEDEF STRONG.
          05 T-A PIC N USAGE NATIONAL.
          05 T-B PIC N(2) USAGE NATIONAL.
       01 P TYPE T-PAIR.
       01 R PIC X(12).
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"A" TO T-A OF P
           MOVE N"BC" TO T-B OF P
           MOVE FUNCTION UPPER-CASE (P) TO R
           IF FUNCTION LENGTH (FUNCTION UPPER-CASE (P)) =
              FUNCTION BYTE-LENGTH (P)
             DISPLAY "UPPER ALNUM"
           ELSE
             DISPLAY "UPPER NOT ALNUM"
           END-IF
           IF FUNCTION LENGTH (FUNCTION REVERSE (P)) =
              FUNCTION BYTE-LENGTH (P)
             DISPLAY "REVERSE ALNUM"
           ELSE
             DISPLAY "REVERSE NOT ALNUM"
           END-IF
           STOP RUN.
