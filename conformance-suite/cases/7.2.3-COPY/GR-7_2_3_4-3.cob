      *>--- conformance-case
      *> id: GR-7_2_3_4-3
      *> rules: [GR-7.2.3.4-3]
      *> accept: {from: 2023}
      *> files: [CPYREC.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.4 GR3 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Fails if a COPY statement without a library-name does not find
      *> the text in the default library: WS-MSG and WS-NUM are not
      *> defined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYDFLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPYREC.
       01  W-NUM-X PIC X(3).
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           MOVE WS-NUM TO W-NUM-X
           DISPLAY W-NUM-X
           STOP RUN.
