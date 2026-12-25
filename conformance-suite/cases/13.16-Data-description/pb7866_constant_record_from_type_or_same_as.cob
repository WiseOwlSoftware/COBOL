      *>--- conformance-case
      *> id: pb7866_constant_record_from_type_or_same_as
      *> rules: [SR-13.16.3-13, 2014-SR-13.16.2-13, SR-13.18.40.3-32,
      *>    2014-SR-13.18.40.2-29, SR-13.16.3-12, 2014-SR-13.16.2-14,
      *>    SR-13.16.3-14, 2014-SR-13.16.2-12]
      *> accept: {from: 2014}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> kb/Work PB7866. The conforming side of the pb7866 refusals: a
      *> CONSTANT RECORD described by TYPE or SAME AS whose description
      *> holds none of the excluded clauses. The TYPE clause excludes
      *> the alignment of the type declaration (2014 13.18.57.3 GR1,
      *> 2023 13.18.57.4 GR1), so the SYNCHRONIZED clause of U is not
      *> one the entry of H specifies. Each item holds the value its
      *> type or model gives it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7866K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T TYPEDEF PIC ZZ9 VALUE " 12".
       01 S PIC X(3) VALUE "ABC".
       01 U TYPEDEF PIC 9(4) BINARY SYNCHRONIZED VALUE 7.
       01 G TYPEDEF.
          05 G1 PIC 99 VALUE 34.
       01 C CONSTANT RECORD TYPE T.
       01 D CONSTANT RECORD SAME AS S.
       01 F CONSTANT RECORD TYPE G.
       01 H CONSTANT RECORD TYPE U.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C = " 12"
               DISPLAY "C OK"
           ELSE
               DISPLAY "C ?"
           END-IF.
           IF D = "ABC"
               DISPLAY "D OK"
           ELSE
               DISPLAY "D ?"
           END-IF.
           IF F = "34"
               DISPLAY "F OK"
           ELSE
               DISPLAY "F ?"
           END-IF.
           IF H = 7
               DISPLAY "H OK"
           ELSE
               DISPLAY "H ?"
           END-IF.
           STOP RUN.
