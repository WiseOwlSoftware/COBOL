      *>--- conformance-case
      *> id: GR-14_8_4_1-p1
      *> rules: [GR-14.8.4.1-p1, GR-14.9.4.4-3]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: what an unchecked violation does is the
      *> implementor's (§2023:14.6.13.1.3 GR8); that CO2, CO3 and the
      *> second CO4 run is WiseOwl COBOL's determination
      *> (docs/conformance/3/D-FATAL-UNCHECKED.md).
      *> §2023:14.8.4.1: "In order to be able to check the conformance
      *> of external items between runtime elements, the EC-EXTERNAL
      *> exception conditions to be checked shall be enabled in both
      *> the activating and activated runtime elements, which for
      *> activated runtime elements shall be before the Environment
      *> division." EX1 has another size in each called program than in
      *> CO1. §2023:14.9.4.4 GR3 e) sets the condition only if
      *> "checking for it is enabled for the associated exception in
      *> both the activated program and activating runtime element", so
      *> without that no condition exists and the program is called. No
      *> called program refers to EX1.
      *> CO2 has no checking, and is called.
      *> CO3 enables it after its environment division, and is called.
      *> CO4 enables it before, so its first CALL finds the condition.
      *> The second CALL of CO4 stands where CO1 has the checking off,
      *> so CO4 is called.
      *> Fails if the condition is checked by one element alone (EXC2,
      *> EXC3 or EXC5), or if it is not found (RAN4 NOT-EXC4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CO1.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX1 PIC X(8) EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           CALL "CO2"
               ON EXCEPTION DISPLAY "EXC2"
               NOT ON EXCEPTION DISPLAY "NOT-EXC2"
           END-CALL.
           CALL "CO3"
               ON EXCEPTION DISPLAY "EXC3"
               NOT ON EXCEPTION DISPLAY "NOT-EXC3"
           END-CALL.
           CALL "CO4"
               ON EXCEPTION DISPLAY "EXC4"
               NOT ON EXCEPTION DISPLAY "NOT-EXC4"
           END-CALL.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING OFF
           CALL "CO4"
               ON EXCEPTION DISPLAY "EXC5"
               NOT ON EXCEPTION DISPLAY "NOT-EXC5"
           END-CALL.
           STOP RUN.
       END PROGRAM CO1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CO2.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX1 PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "RAN2".
           GOBACK.
       END PROGRAM CO2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CO3.
       ENVIRONMENT DIVISION.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX1 PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "RAN3".
           GOBACK.
       END PROGRAM CO3.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CO4.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EX1 PIC X(4) EXTERNAL.
       PROCEDURE DIVISION.
           DISPLAY "RAN4".
           GOBACK.
       END PROGRAM CO4.
