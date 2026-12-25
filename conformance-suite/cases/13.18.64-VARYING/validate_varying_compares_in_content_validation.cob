      *>--- conformance-case
      *> id: validate_varying_compares_in_content_validation
      *> rules: [GR-13.18.64.1-p2, 2002-GR-13.16.62.3-3, 2014-GR-13.18.64.3-3, GR-13.18.64.4-3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.64.1: the VARYING clause establishes counters to
      *> enable a VALIDATE statement to compare different occurrences of
      *> a data item during content validation.
      *> The counters K and M of the table T run in opposite directions,
      *> 1 2 3 and 3 2 1. The content-validation entry (level 88,
      *> §2023:13.18.63) makes a value invalid when T (K) is greater than
      *> T (M), the occurrence at the other end of the table.
      *> T = 121: no occurrence is greater than its opposite one, so no
      *> exception condition exists. T = 112: the third occurrence, 2, is
      *> greater than the first, 1, so EC-VALIDATE-CONTENT exists. T =
      *> 211: the first is greater than the third, and it exists again.
      *> A compiler that compares an occurrence with itself, or that has
      *> no counter at this stage, shows no exception.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DVALC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  T PIC 9 OCCURS 3 VARYING K FROM 1 M FROM 3 BY -1.
               88  T-BAD VALUES 0 THRU 9 ARE INVALID
                   WHEN T (K) > T (M).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-CONTENT SECTION.
           USE AFTER EXCEPTION CONDITION EC-VALIDATE-CONTENT.
       D-C.
           DISPLAY "  EC-VALIDATE-CONTENT".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           >>TURN EC-VALIDATE CHECKING ON
           MOVE "121" TO REC
           DISPLAY "VALIDATE " REC
           VALIDATE REC
           MOVE "112" TO REC
           DISPLAY "VALIDATE " REC
           VALIDATE REC
           MOVE "211" TO REC
           DISPLAY "VALIDATE " REC
           VALIDATE REC
           DISPLAY "DONE"
           STOP RUN.
