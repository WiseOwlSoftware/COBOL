      *>--- conformance-case
      *> id: FMT-7_3_14_2
      *> rules: [FMT-7.3.14.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.14.2 (FLAG-02 directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       >>FLAG-02 I-O-STATUS-07 MOVE-TO-SAME-NAME OFF
       >>FLAG-02 ALL ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLAG02T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       01 WS-B PIC X(5).
       PROCEDURE DIVISION.
       >>FLAG-02 TERMINATE-WITH-VARYING RANGE-EXCEPTION-FOR-INDEX
           MOVE WS-A TO WS-B
           DISPLAY WS-B
       >>FLAG-02 EC-PROGRAM-EXCEPTIONS OFF
           DISPLAY "FLAG-02 OK"
           STOP RUN.
