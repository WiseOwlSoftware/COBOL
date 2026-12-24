      *>--- conformance-case
      *> id: SR-14_9_40_3-4
      *> rules: [SR-14.9.40.3-4, 2014-SR-14.9.36.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR4: "File-name-1 shall be described in a sort-merge
      *> file description entry in the data division." SORT-FILE has an SD
      *> entry.
      *> Fails if the compiler refuses the SORT of a file described by an SD
      *> entry, or returns the records unsorted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTPGM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           MOVE "MELON" TO SORT-KEY
           RELEASE SORT-REC
           MOVE "APPLE" TO SORT-KEY
           RELEASE SORT-REC
           MOVE "GRAPE" TO SORT-KEY
           RELEASE SORT-REC.
       OUT-PROC.
           PERFORM UNTIL WS-EOF = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY SORT-KEY
               END-RETURN
           END-PERFORM.
