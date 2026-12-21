      *>--- conformance-case
      *> id: FMT-7_2_4_2
      *> rules: [FMT-7.2.4.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.2.4.2 (REPLACE statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.2.4.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "AAA".
       01 WS-B PIC X(3) VALUE "BBB".
       PROCEDURE DIVISION.
       REPLACE LEADING ==XX== BY ==WS==.
       MAIN-PARA.
           DISPLAY XX-A.
       REPLACE ALSO TRAILING ==Z== BY ==B==.
           DISPLAY WS-Z.
       REPLACE LAST OFF.
           DISPLAY XX-B.
       REPLACE OFF.
           DISPLAY "DONE".
           STOP RUN.
