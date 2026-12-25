      *>--- conformance-case
      *> id: strong02_call_of_a_zero_length_name
      *> rules: [2002-GR-14.8.4.3-3, 2014-GR-14.9.4.3-3,
      *>    GR-14.9.4.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.4.3 GR3 b) (§2014:14.9.4.3 GR3 b), §2023:14.9.4.4
      *> GR3 b)): "If the program cannot be located or identifier-1
      *> references a zero-length item, the EC-PROGRAM-NOT-FOUND
      *> exception condition is set to exist", and the program is not
      *> called. G has no occurrence of its table the first time, so it
      *> is a zero-length item; the second time it holds the seven
      *> characters of the name of the contained program.
      *> Fails if a program is called with the empty name, if the run
      *> unit ends there, or if the second CALL finds no program.
       PROGRAM-ID. S02ZLM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       01 G.
          05 GC PIC X OCCURS 0 TO 8 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL G
               ON EXCEPTION DISPLAY "NOT FOUND"
               NOT ON EXCEPTION DISPLAY "CALLED WITH NO NAME"
           END-CALL
           MOVE 7 TO N
           MOVE "S02ZLMC" TO G
           CALL G
               ON EXCEPTION DISPLAY "NOT FOUND EITHER"
               NOT ON EXCEPTION DISPLAY "CALLED"
           END-CALL
           STOP RUN.
       PROGRAM-ID. S02ZLMC.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "CONTAINED PROGRAM"
           GOBACK.
       END PROGRAM S02ZLMC.
       END PROGRAM S02ZLM.
