      *>--- conformance-case
      *> id: 1985-GR-VI_4_5_4-7-low-value-85
      *> rules: [1985-GR-VI.4.5.4-7, 1985-SR-VI.4.5.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR7: "When specified as literals in the
      *> SPECIAL-NAMES paragraph, the figurative constants HIGH-VALUE
      *> and LOW-VALUE are associated with those characters having the
      *> highest and lowest positions, respectively, in the native
      *> collating sequence."
      *> The main program, whose collating sequence is the native one,
      *> passes its LOW-VALUE and HIGH-VALUE. In the called program the
      *> ALPHABET clause gives "Z" and LOW-VALUE one position (ALSO,
      *> GR4d.6), and "Y" and HIGH-VALUE another, so under that sequence
      *> the character passed as LOW-VALUE is equal to "Z" and the one
      *> passed as HIGH-VALUE is equal to "Y", and to nothing else that
      *> the clause lists.
      *> A compiler that takes the two constants in the clause from
      *> another sequence, or for the two characters of the program's
      *> own LOW-VALUE and HIGH-VALUE, finds them unequal.
      *> The CLASS clauses hold the same two constants: CLS-LOW holds
      *> the character passed as LOW-VALUE and not "Z", CLS-HIGH the one
      *> passed as HIGH-VALUE and not "Y". A compiler that takes the
      *> constants of a CLASS clause from the program collating sequence
      *> has "Z", the first character of the first position, in CLS-LOW,
      *> and in CLS-HIGH the last of the characters the ALPHABET clause
      *> does not list, which is not the one passed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7MAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WL PIC X.
       01  WH PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE LOW-VALUE TO WL.
           MOVE HIGH-VALUE TO WH.
           CALL "P7SUB" USING WL WH.
           STOP RUN.
       END PROGRAM P7MAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7SUB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS PAIRS.
       SPECIAL-NAMES.
           ALPHABET PAIRS IS "Z" ALSO LOW-VALUE "Y" ALSO HIGH-VALUE
           CLASS CLS-LOW IS LOW-VALUE
           CLASS CLS-HIGH IS HIGH-VALUE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LL PIC X.
       01  LH PIC X.
       PROCEDURE DIVISION USING LL LH.
       SUB-PARA.
           IF LL = "Z"
               DISPLAY "LOW-VALUE WITH Z"
           ELSE
               DISPLAY "LOW-VALUE NOT WITH Z".
           IF LL = "Y"
               DISPLAY "LOW-VALUE WITH Y"
           ELSE
               DISPLAY "LOW-VALUE NOT WITH Y".
           IF LH = "Y"
               DISPLAY "HIGH-VALUE WITH Y"
           ELSE
               DISPLAY "HIGH-VALUE NOT WITH Y".
           IF LH = "Z"
               DISPLAY "HIGH-VALUE WITH Z"
           ELSE
               DISPLAY "HIGH-VALUE NOT WITH Z".
           IF LL IS CLS-LOW
               DISPLAY "LOW-VALUE IN CLS-LOW"
           ELSE
               DISPLAY "LOW-VALUE NOT IN CLS-LOW".
           IF LH IS CLS-HIGH
               DISPLAY "HIGH-VALUE IN CLS-HIGH"
           ELSE
               DISPLAY "HIGH-VALUE NOT IN CLS-HIGH".
           MOVE "Z" TO LL.
           IF LL IS CLS-LOW
               DISPLAY "Z IN CLS-LOW"
           ELSE
               DISPLAY "Z NOT IN CLS-LOW".
           MOVE "Y" TO LH.
           IF LH IS CLS-HIGH
               DISPLAY "Y IN CLS-HIGH"
           ELSE
               DISPLAY "Y NOT IN CLS-HIGH".
           EXIT PROGRAM.
       END PROGRAM P7SUB.
