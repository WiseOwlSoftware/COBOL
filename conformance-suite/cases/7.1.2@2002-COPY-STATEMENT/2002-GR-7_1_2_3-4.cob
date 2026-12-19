      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-4
      *> rules: [2002-GR-7.1.2.3-4]
      *> accept: [2002]
      *> files: [CPYSUPA.cpy]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.2.3 GR4 (COPY statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the review pass of the suite-2002 stage 1
      *> (kb/Work PB7257), its verdict on the earlier test WRONG: GR4:
      *> SUPPRESS means library text "is not listed"; GR6 still copies
      *> it. Output is unaffected, but DISPLAY WS-B shows an unedited
      *> numeric item, breaking the portability rule; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYSUP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       COPY CPYSUPA SUPPRESS.
       01 WS-C PIC X(3) VALUE "END".
       01 WS-BE PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY WS-A
           MOVE WS-B TO WS-BE
           DISPLAY WS-BE
           DISPLAY WS-C
           STOP RUN.
