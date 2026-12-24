      *>--- conformance-case
      *> id: 2002-SR-8_4_3_2-1
      *> rules: [2002-SR-8.4.3.2-1, 2002-SR-8.8.4.1.5-p1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.4.3.2 SR1: "Condition-name-1 shall be associated with
      *> a switch-name in the SPECIAL-NAMES paragraph."
      *> The program associates the two condition-names there and
      *> writes them as the condition of IF, of EVALUATE and of
      *> PERFORM, and the contained program, to which the paragraph
      *> applies too (§2002:12.2.6.3 GR1), writes them without an
      *> entry of its own. The switch is set first, so every line is
      *> known. A program refused, or a condition-name that does not
      *> read the switch, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWCOND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW
               ON STATUS IS SW-UP
               OFF STATUS IS SW-DOWN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW TO ON
           IF SW-UP DISPLAY "IF ON" ELSE DISPLAY "IF OFF" END-IF
           EVALUATE TRUE
               WHEN SW-DOWN DISPLAY "EVALUATE OFF"
               WHEN SW-UP DISPLAY "EVALUATE ON"
               WHEN OTHER DISPLAY "EVALUATE NEITHER"
           END-EVALUATE
           PERFORM COUNT-ONE UNTIL SW-DOWN OR N = 5
           MOVE N TO N-E
           DISPLAY "PERFORMED " N-E
           CALL "SWINNER"
           STOP RUN.
       COUNT-ONE.
           ADD 1 TO N
           IF N = 3 SET SW TO OFF END-IF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWINNER.
       PROCEDURE DIVISION.
       INNER-PARA.
           IF SW-DOWN AND NOT SW-UP
               DISPLAY "CONTAINED OFF"
           ELSE
               DISPLAY "CONTAINED ON"
           END-IF.
       END PROGRAM SWINNER.
       END PROGRAM SWCOND.
