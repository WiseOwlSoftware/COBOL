      *>--- conformance-case
      *> id: 2002-GR-14_8_36_3-14
      *> rules: [2002-GR-14.8.36.3-14, 2014-GR-14.9.36.3-15,
      *>    GR-14.9.40.4-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.3 GR14 (SORT statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test WRONG:
      *> GR14b: "After execution of the SORT statement, the content of
      *> the relative key data item indicates the last record returned
      *> to the file." The expected values are right; the program is not
      *> portable; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTGIV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS STD-ALPHA.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SRTWK".
           SELECT REL-FILE ASSIGN TO "RELOUT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC.
           05 SORT-KEY PIC X(5).
       FD  REL-FILE.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4) VALUE 0.
       01  ED-KEY PIC Z(3)9.
       01  EOF-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORT-FILE ON ASCENDING KEY SORT-KEY
               INPUT PROCEDURE IS GEN-PARA
               GIVING REL-FILE
           MOVE REL-KEY TO ED-KEY
           DISPLAY "KEY " ED-KEY
           OPEN INPUT REL-FILE
           PERFORM UNTIL EOF-FLAG = "Y"
               READ REL-FILE
                   AT END MOVE "Y" TO EOF-FLAG
                   NOT AT END
                       MOVE REL-KEY TO ED-KEY
                       DISPLAY ED-KEY " " REL-REC
               END-READ
           END-PERFORM
           CLOSE REL-FILE
           STOP RUN.
       GEN-PARA.
           MOVE "CHERY" TO SORT-REC
           RELEASE SORT-REC
           MOVE "APPLE" TO SORT-REC
           RELEASE SORT-REC
           MOVE "BERRY" TO SORT-REC
           RELEASE SORT-REC.
