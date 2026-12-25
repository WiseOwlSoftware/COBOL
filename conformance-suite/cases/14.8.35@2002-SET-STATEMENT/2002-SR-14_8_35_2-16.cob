      *>--- conformance-case
      *> id: 2002-SR-14_8_35_2-16
      *> rules: [2002-SR-14.8.35.2-16, 2014-SR-14.9.35.2-16,
      *>    SR-14.9.39.3-16, 2002-SR-14.8.35.2-15, 2014-SR-14.9.35.2-15,
      *>    SR-14.9.39.3-15]
      *> accept: {from: 2002}
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:14.8.35.2 SR16: "HIGHLIGHT and LOWLIGHT shall not both
      *> be specified in the same SET statement." The legal side: three
      *> SET statements have HIGHLIGHT, LOWLIGHT, and HIGHLIGHT with
      *> BLINK; none has the two together. The test
      *> 2002-SR-14_8_35_2-16-2 holds the refusal.
      *> §2002:14.8.35.2 SR15: "Any particular screen-attribute shall
      *> not be specified more than once in a SET statement." HIGHLIGHT
      *> is in the first statement and in the third, once in each.
      *> The later texts have the same rules: §2014:14.9.35.2 SR15 and
      *> SR16, §2023:14.9.39.3 SR15 and SR16.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETHL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "HELLO".
       SCREEN SECTION.
       01 SCR-1.
          05 SCR-F LINE 1 COLUMN 1 PIC X(5) FROM WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SCR-F ATTRIBUTE HIGHLIGHT ON
           DISPLAY "SET 1 DONE"
           SET SCR-F ATTRIBUTE LOWLIGHT OFF
           DISPLAY "SET 2 DONE"
           SET SCR-F ATTRIBUTE HIGHLIGHT OFF BLINK ON
           DISPLAY "SET 3 DONE"
           STOP RUN.
