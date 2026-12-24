      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-6
      *> rules: [2002-SR-A.1.2.2-6]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR6: "Data-name-1, data-name-2, data-name-3,
      *> data-name-4, data-name-5, data-name-6, data-name-7,
      *> data-name-8, data-name-9, data-name-10, and data-name-11 shall
      *> be unique within the CD entry. Within this series any
      *> data-name may be replaced by the reserved word FILLER." The
      *> legal side: the entry has three different data-names and
      *> FILLER in the other eight places, and each item keeps its own
      *> value. A compiler that refuses FILLER in the series, or that
      *> gives two items the same position, fails or prints another
      *> line. The test 2002-SR-A_1_2_2-6-2 holds the refusal of a
      *> data-name used twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED-LEN PIC ZZZ9.
       COMMUNICATION SECTION.
       CD CDIN FOR INPUT
           IN-QUEUE FILLER FILLER FILLER FILLER FILLER
           FILLER IN-LEN FILLER IN-STAT FILLER.
       PROCEDURE DIVISION.
           MOVE "ORDERS" TO IN-QUEUE
           MOVE 42 TO IN-LEN
           MOVE "00" TO IN-STAT
           DISPLAY "[" IN-QUEUE "]"
           MOVE IN-LEN TO ED-LEN
           DISPLAY "[" ED-LEN "]"
           DISPLAY IN-STAT
           STOP RUN.
