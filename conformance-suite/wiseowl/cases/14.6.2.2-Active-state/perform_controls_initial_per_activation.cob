      *>--- conformance-case
      *> id: perform_controls_initial_per_activation
      *> rules: [GR-14.6.2.2-p5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:14.6.2.2 p5 (GR-14.6.2.2-p5): "Whenever
      *> an instance of a function, method, or program is activated, the
      *> control mechanisms for all PERFORM statements contained in that
      *> instance of the function, method, or program are set to their
      *> initial states and the initial program collating sequences are
      *> in effect."
      *> A recursive activation inside a performed range starts with
      *> initial PERFORM controls and falls through the range end of the
      *> outer one; a called program compares in its own collating
      *> sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCTL RECURSIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9 VALUE 0.
       01 LETTER-A PIC X VALUE "A".
       PROCEDURE DIVISION.
       P0.
           ADD 1 TO DEPTH.
           IF DEPTH = 1
               PERFORM PA
               DISPLAY "D1 DONE"
               CALL "PCTN"
               IF LETTER-A > "B" DISPLAY "REV AGAIN" END-IF
               GOBACK
           END-IF.
           GO TO PA.
       PA.
           IF DEPTH = 1
               CALL "PCTL"
               DISPLAY "BACK IN D1"
           END-IF.
       PB.
           IF DEPTH = 2
               DISPLAY "D2 FELL THROUGH"
               SUBTRACT 1 FROM DEPTH
               GOBACK
           END-IF.
       PC.
           DISPLAY "PC".
       END PROGRAM PCTL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PCTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LETTER-A PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           IF LETTER-A < "B" DISPLAY "NATIVE" END-IF.
           GOBACK.
       END PROGRAM PCTN.
