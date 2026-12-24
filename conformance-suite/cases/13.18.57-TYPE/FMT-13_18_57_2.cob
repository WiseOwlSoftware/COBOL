      *>--- conformance-case
      *> id: FMT-13_18_57_2
      *> rules: [FMT-13.18.57.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.57.2 (TYPE clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Format 1 with TO and without; report_type_every_spelling has
      *> format 2. Fails if a form is refused, or the item does not
      *> have the description of its type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPETO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NAME-T IS TYPEDEF PIC X(5).
       01 NUM-T IS TYPEDEF PIC 9(3).
       01 WS-NAME TYPE TO NAME-T.
       01 WS-NUM TYPE NUM-T.
       01 WS-NUM-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "ABCDEFG" TO WS-NAME
           MOVE 1234 TO WS-NUM
           DISPLAY WS-NAME
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E
           STOP RUN.
