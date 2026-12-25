      *>--- conformance-case
      *> id: strong-groups-of-two-types-compared-control
      *> rules: [2002-SR-8.8.4.1.1.2-1, 2014-SR-8.8.4.1.1.2-1,
      *>    SR-8.8.4.2.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of strong-groups-of-two-types-compared: the two
      *> groups are of one type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTWOT-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-PAIR TYPEDEF STRONG.
           05  PA PIC X(3).
       01  T-TWIN TYPEDEF STRONG.
           05  WA PIC X(4).
       01  S1 TYPE T-PAIR.
       01  S2 TYPE T-PAIR.
       01  S3 TYPE T-TWIN.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO PA OF S1 PA OF S2 WA OF S3
           IF S1 = S2
               DISPLAY "EQ T"
           ELSE
               DISPLAY "EQ F"
           END-IF
           STOP RUN.
