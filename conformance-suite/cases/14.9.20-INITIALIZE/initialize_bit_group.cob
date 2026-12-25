      *>--- conformance-case
      *> id: initialize_bit_group
      *> rules: [GR-14.9.20.4-1, 2014-GR-14.9.19.3-1,
      *>    2002-GR-14.8.19.3-1, SR-14.9.20.3-1, 2002-GR-14.8.19.3-2, 2014-GR-14.9.19.3-2, GR-14.9.20.4-2, 2002-SR-14.8.19.2-1, 2014-SR-14.9.19.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.4 GR1: "When identifier-1 references a bit group
      *> item or a national group item, identifier-1 is processed as a
      *> group item." BG has six bits, all 1; INITIALIZE sets B1 and B3
      *> to zeros and does not change the FILLER (GR5 a2). An elementary
      *> item would become 000000.
      *> "When identifier-2 references a bit group item or a national
      *> group item, identifier-2 is processed as an elementary data
      *> item." The four bits 1011 of BS are the sending boolean item: R
      *> is 1011 and four boolean zeros. A group item would be moved as
      *> alphanumeric characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIBITG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BG GROUP-USAGE BIT.
           05 B1 PIC 1(2).
           05 FILLER PIC 1(2).
           05 B3 PIC 1(2).
       01  BS GROUP-USAGE BIT.
           05 S1 PIC 1(2).
           05 S2 PIC 1(2).
       01  R PIC 1(8) USAGE DISPLAY.
       01  W6 PIC X(6).
       01  W8 PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"111111" TO BG
           INITIALIZE BG
           MOVE BG TO W6
           DISPLAY W6
           MOVE B"1011" TO BS
           INITIALIZE R REPLACING BOOLEAN DATA BY BS
           MOVE R TO W8
           DISPLAY W8
           STOP RUN.
