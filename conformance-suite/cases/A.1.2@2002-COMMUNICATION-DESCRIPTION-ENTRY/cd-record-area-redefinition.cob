      *>--- conformance-case
      *> id: cd-record-area-redefinition
      *> rules: [2002-SR-A.1.2.2-5, 2002-SR-A.1.2.2-9,
      *>     2002-SR-A.1.2.2-14, 1985-SR-XIV.2.2.3-5,
      *>     1985-SR-XIV.2.2.3-9, 1985-SR-XIV.2.2.3-14,
      *>    2002-SR-A.1.1.2-p1]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR5, SR9 and SR14: the record description
      *> entries of a CD entry implicitly redefine its record area. A
      *> value moved to a data-name of the entry is read through the
      *> record entry at that position (SYMBOLIC QUEUE 1 to 12, STATUS
      *> KEY of an output CD 9 to 10, SYMBOLIC TERMINAL 15 to 26).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDRA.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS IN-Q
           TEXT LENGTH IS IN-LEN.
       01 IN-1 PIC X(87).
       CD COUT FOR OUTPUT
           DESTINATION COUNT IS D-CNT
           STATUS KEY IS OS.
       01 OUT-1 PIC X(23).
       CD CIO FOR I-O
           SYMBOLIC TERMINAL IS IOT
           STATUS KEY IS IOS.
       01 IO-1 PIC X(33).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE ALL "Z" TO IN-1 OUT-1 IO-1.
           MOVE "QUEUE" TO IN-Q.
           MOVE "TT" TO OS.
           MOVE "TERM" TO IOT.
           DISPLAY IN-1 (1:14).
           DISPLAY OUT-1 (7:4).
           DISPLAY IO-1 (13:14).
           STOP RUN.
