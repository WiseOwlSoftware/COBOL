      *>--- conformance-case
      *> id: FMT-7_2_4_2
      *> rules: [FMT-7.2.4.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> Each alternative of the two formats is written: ALSO and none,
      *> pseudo-text (an empty pseudo-text-2 too), LEADING, TRAILING,
      *> several operand pairs in one statement, LAST OFF and OFF.
      *> §2023:7.2.4.2 (REPLACE statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:7.2.4.4 GR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if a form is refused or its replacement is not made, or
      *> if OFF leaves a replacement in effect (ONE in place of T-1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(3) VALUE "AAA".
       01 WS-B PIC X(3) VALUE "BBB".
       01 T-ONE PIC X(3) VALUE "T-1".
       PROCEDURE DIVISION.
       REPLACE LEADING ==XX== BY ==WS==.
       MAIN-PARA.
           DISPLAY XX-A.
       REPLACE ALSO TRAILING ==Z== BY ==B==.
           DISPLAY WS-Z.
       REPLACE LAST OFF.
           DISPLAY XX-B.
       REPLACE ==T-ONE== BY =="ONE"== ==T-TWO== BY ====
               LEADING ==YY== BY ==WS==
               TRAILING ==-C== BY ==-A==.
           DISPLAY T-ONE T-TWO " " YY-B " " WS-C.
       REPLACE OFF.
           DISPLAY T-ONE.
           DISPLAY "DONE".
           STOP RUN.
