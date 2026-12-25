      *>--- conformance-case
      *> id: 2002-GR-14_8_39_3-3-2
      *> rules: [2002-GR-14.8.39.3-3, 2014-GR-14.9.39.3-3,
      *>    GR-14.9.43.4-3, 2002-GR-14.8.39.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.39.3 GR3 (STRING statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC X(10) VALUE "ABC,DEF".
       01 R1 PIC X(12) VALUE ALL "*".
       01 R2 PIC X(5)  VALUE ALL "*".
       01 R3 PIC X(12) VALUE ALL "*".
       01 R4 PIC X(12) VALUE ALL "*".
       PROCEDURE DIVISION.
           STRING A DELIMITED BY ","
                  "XY" DELIMITED BY SIZE
                  "12345" DELIMITED BY SIZE
                  INTO R1.
           DISPLAY "[" R1 "]".
           STRING "HELLO" "WORLD" DELIMITED BY SIZE INTO R2.
           DISPLAY "[" R2 "]".
           STRING A DELIMITED BY "Z" INTO R3.
           DISPLAY "[" R3 "]".
           STRING A DELIMITED BY "DE" "!" DELIMITED BY SIZE
                  INTO R4.
           DISPLAY "[" R4 "]".
           STOP RUN.
