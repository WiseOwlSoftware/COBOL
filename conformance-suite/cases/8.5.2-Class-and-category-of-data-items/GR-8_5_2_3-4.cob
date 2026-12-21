      *>--- conformance-case
      *> id: GR-8_5_2_3-4
      *> rules: [GR-8.5.2.3-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.2.3 GR4 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from the audit's draft,
      *> confirmed by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(6).
       01 WS-Y PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION UPPER-CASE("abc") TO WS-X
           DISPLAY "[" WS-X "]"
           MOVE FUNCTION REVERSE("abcde") TO WS-Y
           DISPLAY "[" WS-Y "]"
           IF FUNCTION UPPER-CASE("ab") = "AB    "
               DISPLAY "PADDED-EQUAL"
           ELSE
               DISPLAY "NOT-EQUAL"
           END-IF
           STOP RUN.
