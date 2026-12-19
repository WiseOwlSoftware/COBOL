      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_2-p2
      *> rules: [2002-GR-8.3.1.1.2-p2]
      *> accept: [2002]
      *> files: [MYTEXT.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.2 p2 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: The
      *> types of system-names are: ... text-name. MYTEXT is a text-name
      *> (a system-name), so it may also be a data-name; but WS-NUM is
      *> unedited numeric; by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SYSNM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MYTEXT PIC X(4) VALUE "TEXT".
       COPY MYTEXT.
       01 WS-ED PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY MYTEXT
           DISPLAY WS-MSG
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
