      *>--- conformance-case
      *> id: GR-14_9_40_4-1
      *> rules: [GR-14.9.40.4-1, 2014-GR-14.9.36.3-1,
      *>    2002-FMT-14.8.36.1, 2014-FMT-14.9.36.1, FMT-14.9.40.2,
      *>    2002-GR-14.8.36.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR1: "The words ASCENDING and DESCENDING are
      *> transitive across all occurrences of data-name-1 until another word
      *> ASCENDING or DESCENDING is encountered." S-K2 is descending by the
      *> word before S-K1, S-K4 ascending by the word before S-K3.
      *> Fails if a key with no word of its own takes a fixed direction:
      *> S-K2 ascending gives 2AXP first, S-K4 descending 2BXQ first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTTR.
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
           05 S-K1 PIC 9.
           05 S-K2 PIC X.
           05 S-K3 PIC X.
           05 S-K4 PIC X.
       WORKING-STORAGE SECTION.
       01  WS-DATA VALUE "1BXP2AXP2BYP2BXQ1AXP2BXP".
           05 WS-ENT PIC X(4) OCCURS 6 TIMES.
       01  I PIC 9.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON DESCENDING KEY S-K1 S-K2
               ON ASCENDING KEY S-K3 S-K4
               INPUT PROCEDURE IS IN-PROC
               OUTPUT PROCEDURE IS OUT-PROC
           STOP RUN.
       IN-PROC.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 6
               MOVE WS-ENT (I) TO SORT-REC
               RELEASE SORT-REC
           END-PERFORM.
       OUT-PROC.
           PERFORM UNTIL EOF-FLAG = "Y"
               RETURN SORT-FILE
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END DISPLAY SORT-REC
               END-RETURN
           END-PERFORM.
