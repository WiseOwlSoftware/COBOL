      *>--- conformance-case
      *> id: set_screen_attribute
      *> rules: [FMT-14.9.39.2, GR-14.9.39.1-p1, 2014-FMT-14.9.35.1]
      *> accept: {from: 2014}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> Fails if a form of the attribute format is refused.
      *> §2023:14.9.39.2 format 6 (§2014:14.9.35.1 format 6): SET
      *> screen-name-1 ATTRIBUTE and, once or more, BELL, BLINK,
      *> HIGHLIGHT, LOWLIGHT, REVERSE-VIDEO or UNDERLINE with OFF or ON.
      *> The six words stand in choice indicators, so several may stand
      *> before one ON (§2023:5.2.6.4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETATTRB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 SG.
          05 SI LINE 1 COLUMN 1 PIC X(5) FROM W.
       PROCEDURE DIVISION.
       M-P.
           SET SI ATTRIBUTE HIGHLIGHT ON BLINK OFF
           SET SI ATTRIBUTE LOWLIGHT OFF BELL ON
               REVERSE-VIDEO ON UNDERLINE OFF
           SET SG ATTRIBUTE UNDERLINE ON
           SET SI ATTRIBUTE BELL BLINK ON
           DISPLAY "ATTRIBUTES SET"
           STOP RUN.
