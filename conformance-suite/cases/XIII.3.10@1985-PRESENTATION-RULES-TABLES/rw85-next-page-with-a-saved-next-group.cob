      *>--- conformance-case
      *> id: rw85-next-page-with-a-saved-next-group
      *> rules: [1985-GR-XIII.3.10.8-3, 1985-GR-XIII.3.10.8-6]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.8 GR3 c.: for a body group with LINE NEXT PAGE
      *> the page is advanced, and if the saved next group integer was
      *> set it is moved to LINE-COUNTER; if that is less than the
      *> integer of the first LINE NUMBER clause the group is presented
      *> on this page, "Otherwise the RWCS executes page advance
      *> processing" once more. DN ends on line 4, not before its NEXT
      *> GROUP integer 4, so the integer is saved and LINE-COUNTER is
      *> FOOTING 18 (GR6 a.). DE-4 then has line 4: 4 is not less than
      *> 4, and page 2 stays without a body group. DE-5 has line 5: 4
      *> is less than 5, and it is on the next page. Fails if the saved
      *> integer is ignored (DE-4 on page 2), or if every group after
      *> it skips a page (DE-5 on page 5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SE85AR01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SE85AR01.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LC   PIC 99.
       01  WS-LC-X REDEFINES WS-LC PIC XX.
       01  WS-PG   PIC 99.
       01  WS-PG-X REDEFINES WS-PG PIC XX.
       01  WS-WHAT PIC X(4).
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 18.
       01  DA TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "A".
       01  DN TYPE DE LINE PLUS 1 NEXT GROUP 4.
           02  COLUMN 1 PIC X VALUE "N".
       01  DE-4 TYPE DE LINE 4 NEXT PAGE.
           02  COLUMN 1 PIC X VALUE "4".
       01  DE-5 TYPE DE LINE 5 NEXT PAGE.
           02  COLUMN 1 PIC X VALUE "5".
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DA.
           MOVE "DA" TO WS-WHAT.
           PERFORM SHOW-PLACE.
           GENERATE DN.
           MOVE "DN" TO WS-WHAT.
           PERFORM SHOW-PLACE.
           GENERATE DE-4.
           MOVE "DE-4" TO WS-WHAT.
           PERFORM SHOW-PLACE.
           GENERATE DN.
           MOVE "DN" TO WS-WHAT.
           PERFORM SHOW-PLACE.
           GENERATE DE-5.
           MOVE "DE-5" TO WS-WHAT.
           PERFORM SHOW-PLACE.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
       SHOW-PLACE.
           MOVE PAGE-COUNTER TO WS-PG.
           MOVE LINE-COUNTER TO WS-LC.
           DISPLAY WS-WHAT " PAGE " WS-PG-X " LINE " WS-LC-X.
