      *>--- conformance-case
      *> id: pb7732_length_of_item_named_physical
      *> rules: [RV-15.50.4-8, FMT-15.50.2, SR-8.3.2.1-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB7732. The format is LENGTH ( argument-1 [ PHYSICAL ]
      *> ) (§2014:15.46.1, §2023:15.50.2), and PHYSICAL is not a
      *> reserved word (§2014:8.9, §2023:8.9), so argument-1 may be a
      *> data item of that name: the first word is argument-1 and the
      *> second the keyword. The item is seven characters long and lies
      *> where it is defined, so PHYSICAL changes nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7732B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PHYSICAL PIC X(7) VALUE "ABCDEFG".
       01 N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N-E = FUNCTION LENGTH(PHYSICAL)
           DISPLAY "ITEM=" N-E
           COMPUTE N-E = FUNCTION LENGTH(PHYSICAL PHYSICAL)
           DISPLAY "ITEM-PHYSICAL=" N-E
           COMPUTE N-E = FUNCTION BYTE-LENGTH(PHYSICAL PHYSICAL)
           DISPLAY "BYTES-PHYSICAL=" N-E
           STOP RUN.
