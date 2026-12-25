      *>--- conformance-case
      *> id: suite02_sort_record_after_from_and_into
      *> rules: [2002-SR-13.3.5.2-4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.3.5.2 SR4: "A record description entry associated
      *> with file-name-1 shall not be specified in an input-output
      *> statement other than following the word FROM or the word
      *> INTO." The record of the sort file follows INTO in a READ
      *> statement and FROM in a WRITE statement.
      *> Fails if one of the two statements is refused, or does not
      *> move the record: the sorted file then does not hold 1AAA
      *> before 2BBB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SFI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s02sfi1.dat".
           SELECT G ASSIGN TO "s02sfi2.dat".
           SELECT SW ASSIGN TO "s02sfis.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
       FD  G.
       01  G-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05  SW-KEY PIC 9.
           05  FILLER PIC X(3).
       WORKING-STORAGE SECTION.
       01  W-END PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "2BBB" TO F-REC
           WRITE F-REC
           MOVE "1AAA" TO F-REC
           WRITE F-REC
           CLOSE F
           SORT SW ON ASCENDING KEY SW-KEY
               INPUT PROCEDURE IS IN-P
               OUTPUT PROCEDURE IS OUT-P
           MOVE "N" TO W-END
           OPEN INPUT G
           PERFORM UNTIL W-END = "Y"
               READ G AT END MOVE "Y" TO W-END
                   NOT AT END DISPLAY G-REC
               END-READ
           END-PERFORM
           CLOSE G
           STOP RUN.
       IN-P.
           MOVE "N" TO W-END
           OPEN INPUT F
           PERFORM UNTIL W-END = "Y"
               READ F INTO SW-REC AT END MOVE "Y" TO W-END
                   NOT AT END RELEASE SW-REC
               END-READ
           END-PERFORM
           CLOSE F.
       OUT-P.
           MOVE "N" TO W-END
           OPEN OUTPUT G
           PERFORM UNTIL W-END = "Y"
               RETURN SW AT END MOVE "Y" TO W-END
                   NOT AT END WRITE G-REC FROM SW-REC
               END-RETURN
           END-PERFORM
           CLOSE G.
