      *>--- conformance-case
      *> id: SR-14_9_40_3-7
      *> rules: [SR-14.9.40.3-7, 2014-SR-14.9.36.2-7]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.40.3 SR7: "The words THROUGH and THRU are equivalent."
      *> Each procedure range has two paragraphs, and each word is written in
      *> the INPUT and in the OUTPUT phrase.
      *> Fails if either word is refused, or if a range ends at its first
      *> paragraph (A and B are released, and DONE shown, in the second).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SORTTHRU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS SUITE-SEQUENCE.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORTFILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORTFILE.
       01  SR.
           05 SR-KEY PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SORTFILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN-1 THROUGH IN-2
               OUTPUT PROCEDURE IS OUT-1 THRU OUT-2
           MOVE "N" TO WS-EOF
           SORT SORTFILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS IN-1 THRU IN-2
               OUTPUT PROCEDURE IS OUT-1 THROUGH OUT-2
           STOP RUN.
       IN-1.
           MOVE "C" TO SR-KEY
           RELEASE SR.
       IN-2.
           MOVE "A" TO SR-KEY
           RELEASE SR
           MOVE "B" TO SR-KEY
           RELEASE SR.
       OUT-1.
           RETURN SORTFILE AT END MOVE "Y" TO WS-EOF END-RETURN
           PERFORM UNTIL WS-EOF = "Y"
               DISPLAY SR-KEY
               RETURN SORTFILE AT END MOVE "Y" TO WS-EOF
               END-RETURN
           END-PERFORM.
       OUT-2.
           DISPLAY "DONE".
