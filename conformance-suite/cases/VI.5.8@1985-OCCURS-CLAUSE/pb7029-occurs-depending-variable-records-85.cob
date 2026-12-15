      *>--- conformance-case
      *> id: pb7029-occurs-depending-variable-records-85
      *> rules: [1985-GR-VI.5.8.4-5]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.4 GR5, "If format 2 is specified in a record description entry and the associated
      *> file description or sort-merge description entry contains the VARYING phrase of the RECORD clause,
      *> the records are variable length. If the DEPENDING ON phrase of the RECORD clause is not specified,
      *> the content of the data item referenced by data-name-1 of the OCCURS clause must be set to the
      *> number of occurrences to be written before the execution of any RELEASE, REWRITE, or WRITE
      *> statement." The FD has RECORD VARYING and no DEPENDING ON; the record is a count FR-N and FR-N
      *> occurrences of a two-character item. The program sets FR-N before each WRITE: 2 with "AB" "CD",
      *> then 3 with "EF" "GH" "IJ". The records are 5 and 7 characters long, and READ returns each at the
      *> length written, the occurrences following FR-N as the group is shown: "2ABCD", then "3EFGHIJ".
      *> The third READ finds the end of the file ("AT-END"). The statuses after OPEN and the two WRITEs come
      *> first: "00", "00", "00".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ODDVARREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VR-FILE ASSIGN TO "pb7029odd.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS VR-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  VR-FILE
           RECORD VARYING IN SIZE FROM 3 TO 11 CHARACTERS.
       01  VR-REC.
           05  FR-N PIC 9.
           05  FR-ITEM PIC XX OCCURS 1 TO 5 TIMES DEPENDING ON FR-N.
       WORKING-STORAGE SECTION.
       01  VR-STATUS PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT VR-FILE.
           DISPLAY VR-STATUS.
           MOVE 2 TO FR-N.
           MOVE "AB" TO FR-ITEM (1).
           MOVE "CD" TO FR-ITEM (2).
           WRITE VR-REC.
           DISPLAY VR-STATUS.
           MOVE 3 TO FR-N.
           MOVE "EF" TO FR-ITEM (1).
           MOVE "GH" TO FR-ITEM (2).
           MOVE "IJ" TO FR-ITEM (3).
           WRITE VR-REC.
           DISPLAY VR-STATUS.
           CLOSE VR-FILE.
           OPEN INPUT VR-FILE.
           READ VR-FILE
               AT END DISPLAY "UNEXPECTED END"
           END-READ.
           DISPLAY VR-REC.
           READ VR-FILE
               AT END DISPLAY "UNEXPECTED END"
           END-READ.
           DISPLAY VR-REC.
           READ VR-FILE
               AT END DISPLAY "AT-END"
           END-READ.
           CLOSE VR-FILE.
           STOP RUN.
