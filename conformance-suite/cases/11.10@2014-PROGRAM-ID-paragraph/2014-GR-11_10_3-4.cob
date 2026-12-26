      *>--- conformance-case
      *> id: 2014-GR-11_10_3-4
      *> rules: [2014-GR-11.10.3-4, 2002-GR-11.9.3-4, GR-11.10.4-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:11.10.4 GR4 (§2014:11.10.3 GR4, §2002:11.9.3 GR4 the
      *> same): "The RECURSIVE clause specifies that the program and any
      *> programs contained within it are recursive. The program may be
      *> called while it is active and may call itself."
      *> S19RTOP has the clause; S19RLEA stands two levels below it, in
      *> S19RMID, and neither of the two has a clause. S19RLEA calls
      *> itself while it is active: the CALL finds it and the second
      *> activation shows LEAF AGAIN, its N being in the
      *> working-storage that both activations share.
      *> Fails if the attribute reaches only the programs directly
      *> contained in S19RTOP: the CALL then takes its ON EXCEPTION
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19RTOP IS RECURSIVE.
       PROCEDURE DIVISION.
           CALL "S19RMID"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19RMID.
       PROCEDURE DIVISION.
           CALL "S19RLEA"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19RLEA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO N
           IF N = 1
               DISPLAY "LEAF FIRST"
               CALL "S19RLEA"
                   ON EXCEPTION DISPLAY "LEAF NOT RECURSIVE"
               END-CALL
           ELSE
               DISPLAY "LEAF AGAIN"
           END-IF
           GOBACK.
       END PROGRAM S19RLEA.
       END PROGRAM S19RMID.
       END PROGRAM S19RTOP.
