      *>--- conformance-case
      *> id: sd_record_varying_sets_the_length
      *> rules: [FMT-13.4.6.2, 2014-FMT-13.4.5.1, 2002-FMT-13.3.5.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.4.6.2: the record clause of an SD, here with VARYING
      *> and DEPENDING ON. RELEASE takes the size of the record from
      *> W-L and RETURN gives it back (§2023:13.18.43.4 GR13, GR15).
      *> Fails if the clause is refused or is taken without its effect:
      *> W-L is then 99 after RETURN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SDVARY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "SDVARY1".
           SELECT S2 ASSIGN TO "SDVARY2".
       DATA DIVISION.
       FILE SECTION.
       SD  S RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
               DEPENDING ON W-L.
       01  S-R.
           05  S-K PIC 9.
           05  S-T PIC X(5).
       SD  S2 RECORD VARYING 2 TO 6 DEPENDING W-L.
       01  S2-R.
           05  S2-K PIC 9.
           05  S2-T PIC X(5).
       WORKING-STORAGE SECTION.
       01  W-L PIC 99.
       01  W-E PIC Z9.
       01  W-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           SORT S ON ASCENDING KEY S-K
               INPUT PROCEDURE IS IN-P OUTPUT PROCEDURE IS OUT-P.
           MOVE "N" TO W-END.
           SORT S2 ON ASCENDING KEY S2-K
               INPUT PROCEDURE IS IN-2 OUTPUT PROCEDURE IS OUT-2.
           STOP RUN.
       IN-P.
           MOVE "2abcde" TO S-R. MOVE 6 TO W-L. RELEASE S-R.
           MOVE "1xy" TO S-R. MOVE 3 TO W-L. RELEASE S-R.
       OUT-P.
           PERFORM UNTIL W-END = "Y"
               MOVE 99 TO W-L
               RETURN S AT END MOVE "Y" TO W-END
                   NOT AT END MOVE W-L TO W-E
                       IF W-L > 6 MOVE 6 TO W-L END-IF
                       DISPLAY W-E " " S-R (1:W-L)
               END-RETURN
           END-PERFORM.
       IN-2.
           MOVE "4pq" TO S2-R. MOVE 3 TO W-L. RELEASE S2-R.
           MOVE "3r" TO S2-R. MOVE 2 TO W-L. RELEASE S2-R.
       OUT-2.
           PERFORM UNTIL W-END = "Y"
               MOVE 99 TO W-L
               RETURN S2 AT END MOVE "Y" TO W-END
                   NOT AT END MOVE W-L TO W-E
                       IF W-L > 6 MOVE 6 TO W-L END-IF
                       DISPLAY W-E " " S2-R (1:W-L)
               END-RETURN
           END-PERFORM.
