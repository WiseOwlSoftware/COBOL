      *>--- conformance-case
      *> id: group_starts_with_its_first_bit_item
      *> rules: [2002-GR-8.5.1.5.1-p2, 2014-GR-8.5.1.5.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.5.1.5.1 and §2014:8.5.1.5.1: "alignment of the group
      *> is coincident with the first item when that item is a
      *> national data item or a data item of class boolean, object,
      *> or pointer."
      *> GB stands after a PIC X, where a processor can have to align
      *> the first item. The group then starts at that item: both
      *> have one address, which is not that of F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALGBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
          05 F1 PIC X.
          05 GB.
             10 B1 PIC 1(3) USAGE BIT.
             10 X1 PIC X.
       PROCEDURE DIVISION.
       M-P.
           IF ADDRESS OF GB = ADDRESS OF B1
               DISPLAY "BOOLEAN COINCIDENT"
           ELSE
               DISPLAY "BOOLEAN NOT COINCIDENT"
           END-IF
           IF ADDRESS OF GB = ADDRESS OF F1
               DISPLAY "GROUP AT THE START OF THE RECORD"
           ELSE
               DISPLAY "GROUP AFTER F1"
           END-IF
           STOP RUN.
