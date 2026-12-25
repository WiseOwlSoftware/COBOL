      *>--- conformance-case
      *> id: suite14_corresponding_qualifiers_and_no_name
      *> rules: [GR-14.7.6-1, 2014-GR-14.7.5-1, 2002-GR-14.6.5-1,
      *>    1985-GR-VI.6.4.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.7.5 GR1: "are not implicitly or explicitly described
      *> with the keyword FILLER and have the same data-name and the
      *> same qualifiers, if any, up to, but not including, D1 and D2."
      *> Y and Z of GS correspond and are moved. X is qualified by G1 in
      *> one group and by G2 in the other, so it does not correspond;
      *> the entry without a data-name is implicitly FILLER and does not
      *> correspond, and neither does the last item of each group, which
      *> is FILLER explicitly. A compiler that compares only the last
      *> name, or the position, changes A, B or E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W8G4YVV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1.
          05 G1.
             10 X PIC X VALUE "1".
          05 PIC X VALUE "2".
          05 Y PIC X VALUE "3".
          05 GS.
             10 Z PIC X VALUE "4".
          05 FILLER PIC X VALUE "5".
       01 D2.
          05 G2.
             10 X PIC X VALUE "A".
          05 PIC X VALUE "B".
          05 Y PIC X VALUE "C".
          05 GS.
             10 Z PIC X VALUE "D".
          05 FILLER PIC X VALUE "E".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CORRESPONDING D1 TO D2
           DISPLAY D2
           STOP RUN.
