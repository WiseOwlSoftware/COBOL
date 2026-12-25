      *>--- conformance-case
      *> id: sort_using_open_fatal_without_use
      *> rules: [GR-14.9.40.4-12, 2014-GR-14.9.36.3-12,
      *>    2002-GR-14.8.36.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR12 (§2014:14.9.36.3 GR12, §2002:14.8.36.3
      *> GR11): "If a fatal exception condition exists for file-name-1,
      *> the SORT is terminated."
      *> The physical file of U does not exist: status 35 at its
      *> implicit OPEN, a fatal condition, to which no USE procedure
      *> applies. Whether the implementor then ends the run unit or goes
      *> on after the SORT statement (§2023:9.1.13.1), nothing more is
      *> displayed: STOP RUN follows.
      *> Fails if the SORT goes on. A READ of U, which is not open, is a
      *> logic error and the first procedure shows it. Without that READ
      *> the SORT reaches the OPEN of G, whose directory does not exist,
      *> and the second procedure shows that.
       >>TURN EC-I-O-LOGIC-ERROR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUSEFAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "susefatw.tmp".
           SELECT U ASSIGN TO "susefat-never-written.dat"
               FILE STATUS IS S1.
           SELECT V ASSIGN TO "susefatv.dat".
           SELECT G ASSIGN TO "susefat-no-such-dir/g.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR PIC 9.
       FD U.
       01 UR PIC 9.
       FD V.
       01 VR PIC 9.
       FD G.
       01 GR PIC 9.
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-L SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LOGIC-ERROR.
       D-L-P.
           DISPLAY "LOGIC ERROR"
           STOP RUN.
       D-G SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       D-G-P.
           DISPLAY "G OPENED"
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT V
           MOVE 1 TO VR
           WRITE VR
           CLOSE V
           DISPLAY "SORT"
           SORT SW ON ASCENDING KEY SR
               USING U V
               GIVING G
           STOP RUN.
