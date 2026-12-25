      *>--- conformance-case
      *> id: 1985-SR-XVI_3_3_4-L2_1
      *> rules: [1985-SR-XVI.3.3.4-L2.1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XVI_3_3_4-L2_1-control
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.3.3.4: "If a SORT statement appears in an independent
      *> segment, then any input procedures or output procedures
      *> referenced by that SORT statement must be contained: (1)
      *> Totally within non-independent segments, or (2) Wholly within
      *> the same independent segment as that SORT statement."
      *> The SORT statement is in the independent segment 60. Its input
      *> procedure starts in IA, segment 10, which is not independent,
      *> and goes on in IB, segment 70, which is: neither (1) nor (2). A
      *> compiler that looks at the first section only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSRL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "SEGSRLW.DAT".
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
       IB SECTION 70.
       IB-1.
           MOVE "1A" TO SR.
           RELEASE SR.
       X-SEC SECTION 60.
       X-1.
<<         SORT S ASCENDING K INPUT PROCEDURE IA THRU IB
               OUTPUT PROCEDURE O.
           STOP RUN.
