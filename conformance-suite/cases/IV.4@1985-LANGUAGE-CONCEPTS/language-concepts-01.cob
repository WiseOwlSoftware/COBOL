      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IV_4_3-p1
      *> rules: [1985-GR-IV.4.3-p1, 1985-GR-IV.4.3.4-p1]
      *> accept: [85]
      *>---
      *> §1985:IV.4.3 p1; §1985:IV.4.3.4 p1 (LANGUAGE CONCEPTS). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.3-p1, 1985-GR-IV.4.3.4-p1: numbers are described
      * in the decimal standard data format; the USAGE clause selects
      * the radix, the value is the same.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RADIX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N-DISP            PIC 9(4) VALUE 1234.
       01  N-DISP-X REDEFINES N-DISP PIC X(4).
       01  N-COMP            PIC 9(4) COMP VALUE 1234.
       01  N-BIN             PIC 9(4) BINARY VALUE 1234.
       01  N-PACK            PIC 9(4) PACKED-DECIMAL VALUE 1234.
       01  OUT-D             PIC 9(4).
       01  OUT-D-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DISP-CHARS=" N-DISP-X.
           IF N-DISP = N-COMP AND N-DISP = N-BIN AND N-DISP = N-PACK
               DISPLAY "SAME-VALUE OK"
           ELSE
               DISPLAY "SAME-VALUE FAIL".
           ADD N-COMP N-BIN N-PACK GIVING OUT-D.
           MOVE OUT-D TO OUT-D-E
           DISPLAY "SUM=" OUT-D-E.
           EXIT PROGRAM.
       END PROGRAM RADIX.
      *>--- test
      *> id: 1985-GR-IV_4_5-p3
      *> rules: [1985-GR-IV.4.5-p3]
      *> accept: [85]
      *>---
      *> §1985:IV.4.5 p3 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-06.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-IV.4.5-p3: the implementor defines the scope of an
      * external switch. WiseOwl documents RUN UNIT scope (DOC-A.1-191):
      * a SET in PROGA is seen by the separately compiled PROGB.
      * Expect: A=OFF / B=ON / A=ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-3 IS SWA ON STATUS IS SWA-ON OFF STATUS IS SWA-OFF.
       PROCEDURE DIVISION.
       P0.
           IF SWA-OFF DISPLAY "A=OFF" ELSE DISPLAY "A=ON".
           SET SWA TO ON.
           CALL "PROGB".
           IF SWA-ON DISPLAY "A=ON" ELSE DISPLAY "A=OFF".
           EXIT PROGRAM.
       END PROGRAM PROGA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-3 IS SWB ON STATUS IS SWB-ON.
       PROCEDURE DIVISION.
       P0.
           IF SWB-ON DISPLAY "B=ON" ELSE DISPLAY "B=OFF".
           EXIT PROGRAM.
       END PROGRAM PROGB.
      *>--- test
      *> id: pb5924-concatenation-refused-85
      *> rules: [1985-SR-IV.4.2-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:IV.4.2 (cite.py: OK): "A character-string may only be concatenated"
      *> A nonnumeric literal concatenated with the word X and no
      *> separator between: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "Z".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "AB"X.
           STOP RUN.
