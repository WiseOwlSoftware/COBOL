      *>--- conformance-case
      *> id: move_scaled_edited_and_alphabetic_85
      *> rules: [1985-GR-VI.6.19.4-4, 1985-GR-VI.5.9.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR4: a sending item described with P has
      *> zeros in those positions, which are counted in its size
      *> (99PP holding 1200 is "1200"); a numeric edited item is
      *> de-edited for a numeric receiver ($1,234.50 is 1234.50); an
      *> alphabetic receiver is justified and filled with spaces at
      *> its right.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVLEG85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NP PIC 99PP VALUE 1200.
       01 X5 PIC X(5) VALUE "?????".
       01 ED PIC $Z,ZZ9.99.
       01 NV PIC 9(4)V99.
       01 NE PIC 9999.99.
       01 AL PIC A(4) VALUE "ZZZZ".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE NP TO X5.
           DISPLAY "[" X5 "]".
           MOVE 1234.5 TO ED.
           MOVE ED TO NV.
           MOVE NV TO NE.
           DISPLAY "[" ED "] " NE.
           MOVE "AB" TO AL.
           DISPLAY "[" AL "]".
           STOP RUN.
