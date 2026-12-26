      *>--- conformance-case
      *> id: r85_exit_program_sentence_goes_on
      *> rules: [1985-SR-X.5.4.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.5.4.3 SR1: "If an EXIT PROGRAM statement appears in a
      *> consecutive sequence of imperative statements within a
      *> sentence, it must appear as the last statement in that
      *> sequence." EXIT PROGRAM is the last statement of the sequence
      *> of the IF branch, and the sentence goes on after it with the
      *> ELSE branch and, after END-IF, with a DISPLAY.
      *> With Y the called program returns from the branch
      *> (§1985:X.5.4.4 GR2); with N it takes the ELSE branch and goes
      *> on.
      *> Fails if EXIT PROGRAM must be the last statement of the
      *> sentence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPSEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Y-FLAG PIC X VALUE "Y".
       01  N-FLAG PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "EXPSENS" USING Y-FLAG.
           DISPLAY "BACK".
           CALL "EXPSENS" USING N-FLAG.
           DISPLAY "BACK".
           STOP RUN.
       END PROGRAM EXPSEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXPSENS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  F PIC X.
       PROCEDURE DIVISION USING F.
       P1.
           IF F = "Y"
               DISPLAY "YES"
               EXIT PROGRAM
           ELSE
               DISPLAY "NO"
           END-IF
           DISPLAY "GOES ON".
       P2.
           EXIT PROGRAM.
       END PROGRAM EXPSENS.
