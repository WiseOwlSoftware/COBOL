      *>--- conformance-case
      *> id: GR-7_2_3_4-6
      *> rules: [GR-7.2.3.4-6]
      *> accept: {from: 2023}
      *> files: [PSTMT.cpy, WSDATA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.3.4 GR6 (COPY statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYREPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY WSDATA.
       PROCEDURE DIVISION.
           IF WS-X = 1
               COPY PSTMT.
               DISPLAY "B".
           DISPLAY "END"
           STOP RUN.
