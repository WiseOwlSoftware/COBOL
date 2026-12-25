      *>--- conformance-case
      *> id: sort_giving_file_closed_by_input_procedure
      *> rules: [GR-14.9.40.4-9, 2014-GR-14.9.36.3-9,
      *>    2002-GR-14.8.36.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR9 c) (§2014:14.9.36.3 GR9 c), §2002:14.8.36.3
      *> GR8 c)): EC-SORT-MERGE-FILE-OPEN is set to exist "If the file
      *> referenced by file-name-3 is in an open mode when this phase
      *> commences", the phase that writes the sorted records. G is open
      *> when the SORT statement begins, and the input procedure closes
      *> it, so no exception condition exists and G gets the records.
      *> Fails if the open mode of G is tested when the SORT statement
      *> begins: CAUGHT is displayed.
       >>TURN EC-SORT-MERGE-FILE-OPEN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTGCIP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SRTGCIP.srt".
           SELECT G ASSIGN TO "SRTGCIP.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR PIC 9.
       FD  G.
       01  GR PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-FILE-OPEN.
       D-P.
           DISPLAY "CAUGHT".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT G
           SORT SW ASCENDING KEY SR
               INPUT PROCEDURE IS IN-S
               GIVING G
           DISPLAY "SORTED"
           OPEN INPUT G
           PERFORM 2 TIMES
               READ G AT END MOVE "0" TO GR END-READ
               DISPLAY GR
           END-PERFORM
           CLOSE G
           STOP RUN.
       IN-S SECTION.
       IN-P.
           CLOSE G
           MOVE 2 TO SR
           RELEASE SR
           MOVE 1 TO SR
           RELEASE SR.
