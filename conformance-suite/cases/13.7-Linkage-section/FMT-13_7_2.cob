      *>--- conformance-case
      *> id: FMT-13_7_2
      *> rules: [FMT-13.7.2, 2014-FMT-13.7.1, FMT-13.2.1,
      *>    2014-FMT-13.2.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.7.2 (§2014:13.7.1): the linkage section of SUBP has a
      *> constant entry, a type declaration, a 77-level entry and a
      *> record, the four kinds. SUBP shows the two arguments and the
      *> constant, 5, and adds it to LK-B, which has the type and is
      *> WS-B of the caller: 42 + 5 = 47.
      *> Fails if a kind or the order is refused, if the type is not
      *> applied, or if the 77-level or the record is not the argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC X(3) VALUE "ABC".
          05 WS-B PIC 9(2) VALUE 42.
       77 WS-N PIC 9(3) VALUE 7.
       01  WS-B-E PIC Z9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING WS-REC WS-N
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-N-E PIC ZZ9.
       LINKAGE SECTION.
       01 LK-MAX CONSTANT AS 5.
       01 LK-T TYPEDEF PIC 9(2).
       77 LK-N PIC 9(3).
       01 LK-REC.
          05 LK-A PIC X(3).
          05 LK-B TYPE LK-T.
       PROCEDURE DIVISION USING LK-REC LK-N.
           DISPLAY LK-A
           MOVE LK-N TO LK-N-E
           DISPLAY LK-N-E
           MOVE LK-MAX TO LK-N-E
           DISPLAY LK-N-E
           ADD LK-MAX TO LK-B
           GOBACK.
       END PROGRAM SUBP.
