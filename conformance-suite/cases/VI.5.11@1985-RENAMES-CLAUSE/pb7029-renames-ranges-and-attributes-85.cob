      *>--- conformance-case
      *> id: pb7029-renames-ranges-and-attributes-85
      *> rules: [1985-GR-VI.5.11.4-1, 1985-GR-VI.5.11.4-2]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.11.4 GR1, "When data-name-3 is specified, data-name-1 is a group item which includes
      *> all elementary items starting with data-name-2 (if data-name-2 is an elementary item) or the
      *> first elementary item in data-name-2 (if data-name-2 is a group item), and concluding with
      *> data-name-3 (if data-name-3 is an elementary item) or the last elementary item in data-name-3
      *> (if data-name-3 is a group item)", and GR2, "When data-name-3 is not specified, all of the data
      *> attributes of data-name-2 become the data attributes for data-name-1."
      *> GRP holds SUB-1 (E1 "X") and SUB-2 (E2 PIC 999 123 and E3 "ABCD", level 49).
      *> R-E2 renames the elementary E2 and so is numeric of PIC 999 (GR2); R-SUB1 renames the group
      *> SUB-1; R-SPAN renames SUB-1 THRU E2, the items E1 and E2 (GR1); R-ALLE renames E1 THRU E3.
      *> Expected: R-E2 = 123 is true and ADD 1 TO R-E2 changes E2 to 124; R-SUB1 reads "X"; R-SPAN reads
      *> "X124" and R-ALLE "X124ABCD"; MOVE "Q987" TO R-SPAN stores "Q" in E1 and 987 in E2, so E1 reads
      *> "Q", E2 equals 987 and GRP reads "Q987ABCD"; MOVE ALL "Z" TO R-ALLE sets all eight positions
      *> and reads back "ZZZZZZZZ".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENRANGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GRP.
           03  SUB-1.
               05  E1 PIC X VALUE "X".
           03  SUB-2.
               49  E2 PIC 999 VALUE 123.
               49  E3 PIC XXXX VALUE "ABCD".
       66  R-E2 RENAMES E2.
       66  R-SUB1 RENAMES SUB-1 OF GRP.
       66  R-SPAN RENAMES SUB-1 THRU E2.
       66  R-ALLE RENAMES E1 THRU E3 IN GRP.
       PROCEDURE DIVISION.
       P1.
           IF R-E2 = 123 DISPLAY "R-E2 = 123" ELSE DISPLAY "R-E2 BAD".
           ADD 1 TO R-E2.
           IF E2 = 124 DISPLAY "E2 = 124" ELSE DISPLAY "E2 BAD".
           DISPLAY "R-SUB1=" R-SUB1.
           DISPLAY "R-SPAN=" R-SPAN.
           DISPLAY "R-ALLE=" R-ALLE.
           MOVE "Q987" TO R-SPAN.
           DISPLAY "E1=" E1.
           IF E2 = 987 DISPLAY "E2 = 987" ELSE DISPLAY "E2 BAD".
           DISPLAY "GRP=" GRP.
           MOVE ALL "Z" TO R-ALLE.
           DISPLAY "R-ALLE=" R-ALLE.
           STOP RUN.
