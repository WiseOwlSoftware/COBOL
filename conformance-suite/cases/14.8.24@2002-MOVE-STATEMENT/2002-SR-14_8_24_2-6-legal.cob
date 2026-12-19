      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-6-legal
      *> rules: [2002-SR-14.8.24.2-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR6 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZEROMV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AN-ITEM  PIC X(3) VALUE "ABC".
       01 NUM-ITEM PIC 9(3) VALUE 123.
       01 ALP-ITEM PIC A(3) VALUE "XYZ".
       01  NUM-ITEM-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE ZERO TO AN-ITEM
           MOVE ZERO TO NUM-ITEM
           MOVE SPACES TO ALP-ITEM
           DISPLAY "[" AN-ITEM "]"
           MOVE NUM-ITEM TO NUM-ITEM-E
           DISPLAY "[" NUM-ITEM-E "]"
           DISPLAY "[" ALP-ITEM "]"
           STOP RUN.
