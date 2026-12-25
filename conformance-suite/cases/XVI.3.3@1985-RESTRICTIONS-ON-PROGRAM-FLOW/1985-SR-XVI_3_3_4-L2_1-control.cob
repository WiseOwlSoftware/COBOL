      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_4-L2_1-control
      *> rules: [1985-SR-XVI.3.3.4-L2.1]
      *> accept: [85]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-XVI_3_3_4-L2_1: the same program,
      *> whose input procedure lies in the segments 10 and 20, "Totally
      *> within non-independent segments" (§1985:XVI.3.3.4). It releases
      *> the keys 2 and 1, and the output procedure shows the letters of
      *> the keys 1 and 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSRLC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "SEGSRLCW.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  SR.
           02 K PIC 9.
           02 T PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO X-1.
       O SECTION 30.
       O-1.
           RETURN S AT END GO TO O-9.
           DISPLAY T.
           GO TO O-1.
       O-9.
           EXIT.
       IA SECTION 10.
       IA-1.
           MOVE "2B" TO SR.
           RELEASE SR.
       IB SECTION 20.
       IB-1.
           MOVE "1A" TO SR.
           RELEASE SR.
       X-SEC SECTION 60.
       X-1.
           SORT S ASCENDING K INPUT PROCEDURE IA THRU IB
               OUTPUT PROCEDURE O.
           STOP RUN.
