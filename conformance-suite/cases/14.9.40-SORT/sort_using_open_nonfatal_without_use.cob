      *>--- conformance-case
      *> id: sort_using_open_nonfatal_without_use
      *> rules: [GR-14.9.40.4-12, 2014-GR-14.9.36.3-12,
      *>    2002-GR-14.8.36.3-11]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.4 GR12 a) (§2014:14.9.36.3 GR12, §2002:14.8.36.3
      *> GR11), of a nonfatal exception condition of the implicit OPEN:
      *> "if there is no applicable USE procedure, the SORT statement
      *> continues as if the exception condition did not exist."
      *> H holds the physical file of G open for itself, so the OPEN of
      *> G has the status 61, a nonfatal condition. G has no USE
      *> procedure, and that of EC-I-O-LOGIC-ERROR does not apply to
      *> 61. The SORT continues with the READ of G, which is not open:
      *> 47, a logic error, whose procedure displays the status and
      *> stops the run unit.
      *> Fails if the SORT ends at the OPEN, the rule of the MERGE
      *> statement (§2023:14.9.24.4 GR7 a): AFTER THE SORT 61.
       >>TURN EC-I-O-LOGIC-ERROR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M901SNF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "m901snfw.tmp".
           SELECT H ASSIGN TO "m901snfg.dat"
               SHARING WITH NO OTHER.
           SELECT G ASSIGN TO "m901snfg.dat" FILE STATUS IS SG.
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR PIC X(4).
       FD  H.
       01  HR PIC X(4).
       FD  G.
       01  GR PIC X(4).
       WORKING-STORAGE SECTION.
       01  SG PIC XX VALUE "--".
       01  E PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-L SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-LOGIC-ERROR.
       D-L-P.
           DISPLAY "LOGIC ERROR " SG
           STOP RUN.
       END DECLARATIVES.
       M SECTION.
       M-P.
           OPEN OUTPUT H
           MOVE "9HLD" TO HR
           WRITE HR
           CLOSE H
           OPEN INPUT H
           DISPLAY "SORT"
           SORT SW ON ASCENDING KEY SR
               USING G
               OUTPUT PROCEDURE IS SHOW
           DISPLAY "AFTER THE SORT " SG
           STOP RUN.
       SHOW SECTION.
       SHOW-P.
           PERFORM UNTIL E = "Y"
               RETURN SW
                   AT END MOVE "Y" TO E
                   NOT AT END DISPLAY SR
               END-RETURN
           END-PERFORM.
