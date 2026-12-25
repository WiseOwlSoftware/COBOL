      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_4-1
      *> rules: [1985-SR-XVI.3.3.4-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XVI_3_3_4-1-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.3.3.4: "If a SORT statement appears in a section that
      *> is not an independent segment, then any input procedures or
      *> output procedures referenced by that SORT statement must
      *> appear: (1) Totally within non-independent segments, or (2)
      *> Wholly contained in a single independent segment."
      *> The SORT statement is in segment 0. Its input procedure starts
      *> in IA, segment 10, which is not independent, and goes on in IB,
      *> segment 60, which is: neither (1) nor (2). A compiler that
      *> looks at the first section only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSR1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "SEGSR1W.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  SR.
           02 K PIC 9.
           02 T PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
<<         SORT S ASCENDING K INPUT PROCEDURE IA THRU IB
               OUTPUT PROCEDURE O.
           STOP RUN.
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
       IB SECTION 60.
       IB-1.
           MOVE "1A" TO SR.
           RELEASE SR.
