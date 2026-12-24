      *>--- conformance-case
      *> id: SR-13_4_6_3-2
      *> rules: [SR-13.4.6.3-2, GR-13.4.6.1-p1, 2014-SR-13.4.5.2-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.4.6.3 SR2 (§2014:13.4.5.2 SR2): one or more record
      *> description entries belong to the SD. This one has two, and
      *> both are descriptions of the records of the file: a record
      *> released as SORT-REC2 is sorted by the key of SORT-REC, and
      *> each record comes back in the area of both. pb345-sd-no-record
      *> has the refusal of an SD without one.
      *> Fails if the second entry is refused or has an area of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDREC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC 9(3).
       01  SORT-REC2 PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE 333 TO SORT-KEY
           RELEASE SORT-REC
           MOVE 111 TO SORT-KEY
           RELEASE SORT-REC
           MOVE "222" TO SORT-REC2
           RELEASE SORT-REC2.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SORT-REC2
               END-RETURN
           END-PERFORM.
