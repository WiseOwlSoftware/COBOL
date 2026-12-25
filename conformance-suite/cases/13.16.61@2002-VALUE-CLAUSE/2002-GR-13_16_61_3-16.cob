      *>--- conformance-case
      *> id: 2002-GR-13_16_61_3-16
      *> rules: [2002-GR-13.16.61.3-16, 2014-GR-13.18.63.3-17,
      *>    GR-13.18.63.4-19]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.3 GR16 (§2014:13.18.63.3 GR17, §2023:13.18.63.4
      *> GR19): "The characteristics of a condition-name are implicitly
      *> those of its conditional variable." WS-NUM is numeric, so its
      *> value 10 is compared with 5 and 20 as numbers and is in the
      *> range. Fails if the values are compared as characters: "10" is
      *> below "5" then, and the program displays OUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNDCHR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 99 VALUE 0.
          88 NUM-MID VALUE 5 THRU 20.
       PROCEDURE DIVISION.
           MOVE 10 TO WS-NUM
           IF NUM-MID
               DISPLAY "IN"
           ELSE
               DISPLAY "OUT"
           END-IF
           STOP RUN.
