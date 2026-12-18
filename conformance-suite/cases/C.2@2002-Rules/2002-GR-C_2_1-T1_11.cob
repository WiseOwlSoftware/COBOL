      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_11
      *> rules: [2002-GR-C.2.1-T1.11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 11 (?). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORIYA1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-କ PIC X(3) VALUE "ONE".
       01 X-ଖ PIC X(3) VALUE "TWO".
       01 X-ର PIC X(5) VALUE "THREE".
       PROCEDURE DIVISION.
           DISPLAY X-କ.
           DISPLAY X-ଖ.
           DISPLAY X-ର.
           STOP RUN.
