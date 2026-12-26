      *>--- conformance-case
      *> id: program-sequence-applies-to-the-second-key-85
      *> rules: [1985-GR-VI.4.4.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.4.4 GR8: "The program collating sequence established
      *> in the OBJECT-COMPUTER paragraph is applied to any nonnumeric
      *> merge or sort keys unless the COLLATING SEQUENCE phrase is
      *> specified in the respective SORT or MERGE statement."
      *> In the program collating sequence C is before B and B before
      *> A. The records AA, AC, CA and CC, sorted on ascending K1 and
      *> K2 without the phrase, come back CC, CA, AC, AA. F1 holds CC
      *> and AA, F2 holds CA and AC, each in that order, and their
      *> MERGE gives the same four.
      *> Fails if the sequence is applied to the first key alone: with
      *> K2 in the native sequence CA is before CC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCSKEY2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS CBA-ORDER.
       SPECIAL-NAMES.
           ALPHABET CBA-ORDER IS "C" "B" "A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pcskey2s.dat".
           SELECT F1 ASSIGN TO "pcskey21.dat".
           SELECT F2 ASSIGN TO "pcskey22.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SF.
       01  SF-R.
           05  K1 PIC X.
           05  K2 PIC X.
       FD  F1.
       01  R1 PIC XX.
       FD  F2.
       01  R2 PIC XX.
       WORKING-STORAGE SECTION.
       01  AT-THE-END PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           DISPLAY "SORT".
           SORT SF ON ASCENDING KEY K1 K2
               INPUT PROCEDURE IS GIVE-SEC
               OUTPUT PROCEDURE IS SHOW-SEC.
           OPEN OUTPUT F1 F2.
           MOVE "CC" TO R1.
           WRITE R1.
           MOVE "AA" TO R1.
           WRITE R1.
           MOVE "CA" TO R2.
           WRITE R2.
           MOVE "AC" TO R2.
           WRITE R2.
           CLOSE F1 F2.
           DISPLAY "MERGE".
           MERGE SF ON ASCENDING KEY K1 K2
               USING F1 F2
               OUTPUT PROCEDURE IS SHOW-SEC.
           STOP RUN.
       GIVE-SEC SECTION.
       GIVE-1.
           MOVE "AA" TO SF-R.
           RELEASE SF-R.
           MOVE "AC" TO SF-R.
           RELEASE SF-R.
           MOVE "CA" TO SF-R.
           RELEASE SF-R.
           MOVE "CC" TO SF-R.
           RELEASE SF-R.
       SHOW-SEC SECTION.
       SHOW-1.
           MOVE "N" TO AT-THE-END.
           PERFORM SHOW-2 UNTIL AT-THE-END = "Y".
           GO TO SHOW-EXIT.
       SHOW-2.
           RETURN SF AT END MOVE "Y" TO AT-THE-END.
           IF AT-THE-END = "N" DISPLAY SF-R.
       SHOW-EXIT.
           EXIT.
