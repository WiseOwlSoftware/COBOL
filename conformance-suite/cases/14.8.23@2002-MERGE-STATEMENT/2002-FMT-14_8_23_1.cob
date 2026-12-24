      *>--- conformance-case
      *> id: 2002-FMT-14_8_23_1
      *> rules: [2002-FMT-14.8.23.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.1: the word COLLATING is not underlined in the
      *> MERGE format, so SEQUENCE alone begins the phrase, and
      *> alphabet-name-1 is followed by alphabet-name-2. The program
      *> collating sequence orders B before A and STANDARD-1 orders A
      *> before B: the order printed is the phrase's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A"
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET ALN FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "mrgseq1.dat".
           SELECT F2 ASSIGN TO "mrgseq2.dat".
           SELECT SW ASSIGN TO "mrgseq.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X.
       FD F2.
       01 R2 PIC X.
       SD SW.
       01 SW-R PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2
           MOVE "B" TO R1
           WRITE R1
           MOVE "A" TO R2
           WRITE R2
           CLOSE F1 F2
           MERGE SW ASCENDING SW-R
               SEQUENCE IS ISO-SEQ ALN
               USING F1 F2
               OUTPUT PROCEDURE IS OUT-P
           STOP RUN.
       OUT-P.
           PERFORM 2 TIMES
               RETURN SW AT END DISPLAY "AT END"
                   NOT AT END DISPLAY SW-R
               END-RETURN
           END-PERFORM.
