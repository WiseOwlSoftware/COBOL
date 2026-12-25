      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-15
      *> rules: [2002-SR-A.1.2.2-15, 1985-SR-XIV.2.2.3-15,
      *>    1985-GR-III.2-p39]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR15 (§1985:XIV.2.2.3 SR15): "Data-name-1,
      *> data-name-2, data-name-3, data-name-4, data-name-5, and
      *> data-name-6 shall be unique within the CD entry. Within this
      *> series, any data-name may be replaced by the reserved word
      *> FILLER." The legal side: the entry has three different
      *> data-names and FILLER in the other three places, and is
      *> accepted. The record after the entry shows that each item is
      *> at its own position. The tests 2002-SR-A_1_2_2-15-2 and
      *> 2002-SR-A_1_2_2-15-3 hold the refusal of a data-name used
      *> twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDFILL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TL-ED PIC Z(3)9.
       COMMUNICATION SECTION.
       CD COMM-IO FOR I-O
           FILLER FILLER TERM-ID TEXT-LEN FILLER STAT-KEY.
       01 IO-REC.
           02 R-HEAD PIC X(14).
           02 R-TERM PIC X(12).
           02 R-TAIL PIC X(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDEFGHIJKL" TO TERM-ID
           MOVE 42 TO TEXT-LEN
           MOVE "99" TO STAT-KEY
           DISPLAY TERM-ID
           MOVE TEXT-LEN TO TL-ED
           DISPLAY TL-ED
           DISPLAY STAT-KEY
           DISPLAY R-TERM
           DISPLAY R-TAIL (6:2)
           STOP RUN.
