      *>--- conformance-case
      *> id: GR-12_3_6_4-10
      *> rules: [GR-12.3.6.4-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:12.3.6.4 GR10 (OBJECT-COMPUTER paragraph). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:12.3.6.4
      *> GR10) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NAT IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD SF.
       01 SR PIC X.
       WORKING-STORAGE SECTION.
       01 C1 PIC X VALUE "1".
       01 C2 PIC X VALUE "A".
       01 LOW-C PIC X.
       01 FIRST-C PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SORT SF ON ASCENDING KEY SR COLLATING SEQUENCE IS NAT
               INPUT PROCEDURE IS P-IN
               OUTPUT PROCEDURE IS P-OUT
           IF C1 < C2
               MOVE C1 TO LOW-C
           ELSE
               MOVE C2 TO LOW-C
           END-IF
           IF FIRST-C = LOW-C
               DISPLAY "NATIVE ORDER"
           ELSE
               DISPLAY "OTHER ORDER"
           END-IF
           STOP RUN.
       P-IN.
           MOVE C2 TO SR
           RELEASE SR
           MOVE C1 TO SR
           RELEASE SR.
       P-OUT.
           RETURN SF
               AT END MOVE SPACE TO FIRST-C
               NOT AT END MOVE SR TO FIRST-C
           END-RETURN.
       END PROGRAM CSEQ.
