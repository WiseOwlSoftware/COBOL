      *>--- conformance-case
      *> id: pop_of_a_state_saved_in_an_earlier_unit
      *> rules: [GR-7.3.20.4-1, GR-7.3.20.4-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.20.4 GR2 calls a POP directive unsuccessful whose
      *> state was not saved "in this compilation group". The state is
      *> saved in the first compilation unit and restored in the
      *> second, so V is 1 there.
      *> Fails if the saved states end with the compilation unit: V
      *> then stays 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPUNIT.
       PROCEDURE DIVISION.
       MAIN-P.
       >>DEFINE V AS 1
       >>PUSH DEFINE
       >>DEFINE V AS 2 OVERRIDE
       >>IF V = 2
           DISPLAY "FIRST UNIT V IS 2"
       >>END-IF
           CALL "POPUNIT2"
           STOP RUN.
       END PROGRAM POPUNIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPUNIT2.
       PROCEDURE DIVISION.
       MAIN-P.
       >>POP DEFINE
       >>IF V = 1
           DISPLAY "SECOND UNIT V IS 1"
       >>ELSE
           DISPLAY "SECOND UNIT V IS LOST"
       >>END-IF
           GOBACK.
       END PROGRAM POPUNIT2.
