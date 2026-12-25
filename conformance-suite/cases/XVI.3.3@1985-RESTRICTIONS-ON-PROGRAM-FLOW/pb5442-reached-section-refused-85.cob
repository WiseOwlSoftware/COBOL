      *>--- conformance-case
      *> id: pb5442-reached-section-refused-85
      *> rules: [1985-SR-XVI.3.3.2-p1, 1985-SR-XVI.3.3.2-2]
      *> requires: [segment-numbers-removed-2002]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5442-reached-section-refused-85-control
      *>---
      *> §1985:XVI.3.3.2: "A PERFORM statement that appears in a section
      *> that is not in an independent segment can have within its
      *> range, in addition to any declarative sections whose execution
      *> is caused within that range, only one of the following"
      *> §1985:VI.6.21.4 GR11: "includes all statements that are
      *> executed as the result of a transfer of control by CALL, EXIT,
      *> GO TO, and PERFORM statements in the range of the PERFORM
      *> statement"
      *> A-1 goes to B-1, so B-SEC of segment 10 is in the range beside
      *> A-SEC and C-SEC of segment 60. In the control B-SEC has segment
      *> 60 as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5442RR.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
<<         PERFORM A-SEC THRU C-SEC.
           DISPLAY "DONE".
           STOP RUN.
       A-SEC SECTION 60.
       A-1.
           DISPLAY "A".
           GO TO B-1.
       B-SEC SECTION 10.
       B-1.
           DISPLAY "B".
       C-SEC SECTION 60.
       C-1.
           DISPLAY "C".
