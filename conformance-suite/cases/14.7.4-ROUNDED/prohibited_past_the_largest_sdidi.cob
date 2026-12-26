      *>--- conformance-case
      *> id: prohibited_past_the_largest_sdidi
      *> rules: [2014-GR-14.7.3.2-11, 2014-GR-14.7.3.2-7, GR-14.7.4.3-7]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-3, A.3-14, A.3-46]
      *> source-format: fixed
      *>---
      *> §2014:14.7.3.2 GR7 (§2023:14.7.4.3 GR7): "If the PROHIBITED
      *> phrase is specified, and the arithmetic value cannot be
      *> represented exactly in the resultant identifier, the
      *> EC-SIZE-TRUNCATION exception condition is set to exist, the
      *> size error condition exists, and the content of the resultant
      *> identifier is unchanged."
      *> §2014:14.7.3.2 GR11 sets EC-SIZE-OVERFLOW for a value rounded
      *> past the largest standard-decimal intermediate data item when
      *> "no other exception condition has been raised in the rounding
      *> process".
      *> C: 9.99E+6144 has three digits, which E holds exactly.
      *> P: the largest such value has 34 digits. E holds three, and
      *> rounding to three would pass the limit, but PROHIBITED has
      *> raised EC-SIZE-TRUNCATION: GR11 does not apply, and E keeps its
      *> 1.
      *> Fails if the limit is tested before PROHIBITED is: the
      *> condition is then EC-SIZE-OVERFLOW.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROHSDI.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC +9.99E+9999.
       01  RAISED PIC X(20).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO E
           COMPUTE E ROUNDED MODE IS PROHIBITED =
               9.99E+6144
               ON SIZE ERROR DISPLAY "C SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "C STORED " E
           END-COMPUTE
           MOVE 1 TO E
           COMPUTE E ROUNDED MODE IS PROHIBITED =
               9.999999999999999999999999999999999E+6144
               ON SIZE ERROR
                   MOVE FUNCTION EXCEPTION-STATUS TO RAISED
                   DISPLAY "P SIZE ERROR " E " " RAISED
               NOT ON SIZE ERROR DISPLAY "P STORED " E
           END-COMPUTE
           STOP RUN.
