      *>--- conformance-case
      *> id: GR-9_1_7_2-p3
      *> rules: [GR-9.1.7.2-p3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.7.2 (Organization). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2023 new-06 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LSLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT W ASSIGN TO "lslen.dat"
               ORGANIZATION IS RECORD SEQUENTIAL.
           SELECT F ASSIGN TO "lslen.dat"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD W.
       01 W-REC PIC X(9).
       FD F RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
           DEPENDING ON L.
       01 F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 L PIC 9.
       PROCEDURE DIVISION.
           OPEN OUTPUT W
           MOVE X"41420A0D0A434445" TO W-REC
           MOVE "F" TO W-REC(9:1)
           WRITE W-REC
           CLOSE W
           OPEN INPUT F
           PERFORM 4 TIMES
               MOVE ALL "#" TO F-REC
               READ F
                   AT END DISPLAY "END " FS
                   NOT AT END DISPLAY L " [" F-REC "] " FS
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
