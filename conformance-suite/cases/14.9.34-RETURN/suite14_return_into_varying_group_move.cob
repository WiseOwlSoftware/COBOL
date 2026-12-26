      *>--- conformance-case
      *> id: suite14_return_into_varying_group_move
      *> rules: [2002-GR-14.8.32.3-5, 2014-GR-14.9.32.3-5,
      *>    GR-14.9.34.4-5, 1985-GR-XI.4.3.4-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2014:14.9.32.3 GR5 b (§2002:14.8.32.3 GR5, §2023:14.9.34.4
      *> GR5): "If the file description entry contains a RECORD IS
      *> VARYING clause, the implied move is an alphanumeric group
      *> move."
      *> The one record of SV and of SF is PIC 9(4), and the receiver
      *> is PIC ZZZZZ9. SF has fixed-length records, so its implied
      *> move is elementary and edits the value 12. SV has the RECORD
      *> IS VARYING clause; a group move edits nothing, so the four
      *> characters 0012 are stored at the left with two spaces after
      *> them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W3E1561C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SV ASSIGN TO "w14rv.tmp".
           SELECT SF ASSIGN TO "w14rf.tmp".
       DATA DIVISION.
       FILE SECTION.
       SD  SV RECORD IS VARYING IN SIZE FROM 4 TO 6 CHARACTERS.
       01  SV-R PIC 9(4).
       SD  SF.
       01  SF-R PIC 9(4).
       WORKING-STORAGE SECTION.
       01  T PIC ZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           SORT SF ON ASCENDING KEY SF-R
               INPUT PROCEDURE IS IN-F
               OUTPUT PROCEDURE IS OUT-F
           SORT SV ON ASCENDING KEY SV-R
               INPUT PROCEDURE IS IN-V
               OUTPUT PROCEDURE IS OUT-V
           STOP RUN.
       IN-F SECTION.
       IN-F-P.
           MOVE 12 TO SF-R
           RELEASE SF-R.
       OUT-F SECTION.
       OUT-F-P.
           RETURN SF INTO T
               AT END DISPLAY "AT END"
           END-RETURN
           DISPLAY "<" T ">".
       IN-V SECTION.
       IN-V-P.
           MOVE 12 TO SV-R
           RELEASE SV-R.
       OUT-V SECTION.
       OUT-V-P.
           RETURN SV INTO T
               AT END DISPLAY "AT END"
           END-RETURN
           DISPLAY "<" T ">".
