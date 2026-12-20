      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-5
      *> rules: [2002-GR-7.1.2.3-5]
      *> accept: [2002]
      *> files: [LIBTXT5.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR5 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the confirm record (UNDECIDED) of the
      *> suite-2002 run, its library texts renamed apart from another
      *> test's of the folder by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LISTCPY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>LISTING ON
       COPY LIBTXT5.
       01  WS-AFTER PIC X(5) VALUE "AFTER".
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           DISPLAY WS-AFTER
           STOP RUN.
