      *>--- conformance-case
      *> id: SR-8_8_4_2_3-3
      *> rules: [SR-8.8.4.2.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.8.4.2.3 SR3: "All literals shall be of class
      *> alphanumeric, national, or numeric." A literal of each of the
      *> three classes is compared with an item of its class. The
      *> alphabet AL-1 puts B before C.
      *> Fails if a literal of one of the three classes is refused or
      *> has another value. A boolean literal is refused by
      *> l1c32-relation-boolean-literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELLIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL-1.
       SPECIAL-NAMES.
           ALPHABET AL-1 IS "ABC".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 123.
       01 WS-ALP PIC X(3) VALUE "ABC".
       01 WS-NAT PIC N(3) VALUE N"XYZ".
       PROCEDURE DIVISION.
           IF WS-NUM = 123
               DISPLAY "NUM EQ"
           ELSE
               DISPLAY "NUM NE"
           END-IF
           IF WS-NUM < 200
               DISPLAY "NUM LT"
           ELSE
               DISPLAY "NUM NOT LT"
           END-IF
           IF WS-ALP = "ABC"
               DISPLAY "ALP EQ"
           ELSE
               DISPLAY "ALP NE"
           END-IF
           IF WS-ALP > "ABB"
               DISPLAY "ALP GT"
           ELSE
               DISPLAY "ALP NOT GT"
           END-IF
           IF WS-NAT = N"XYZ"
               DISPLAY "NAT EQ"
           ELSE
               DISPLAY "NAT NE"
           END-IF
           STOP RUN.
